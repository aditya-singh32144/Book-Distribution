import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/firebase/firebase_init.dart';
import '../domain/app_user.dart';

enum AuthFailureCode {
  invalidPhone,
  invalidOtp,
  tooManyRequests,
  networkError,
  sessionExpired,
  firebaseNotConfigured,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code, [this.message]);

  final AuthFailureCode code;
  final String? message;
}

abstract class AuthRepository {
  Stream<AuthSession?> authStateChanges();

  AuthSession? get currentSession;

  Future<void> sendOtp({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function() onAutoVerified,
    required void Function(AuthFailure failure) onFailed,
  });

  Future<AuthSession> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<void> signOut();
}

/// Normalizes an Indian or E.164 phone number, defaulting to `+91`.
String normalizePhoneNumber(String rawInput) {
  final cleaned = rawInput.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  if (cleaned.isEmpty) return '';
  if (cleaned.startsWith('+')) return cleaned;
  if (cleaned.length == 10 && RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned)) {
    return '+91$cleaned';
  }
  if (cleaned.length == 12 && cleaned.startsWith('91')) {
    return '+$cleaned';
  }
  return '+91$cleaned';
}

bool isValidIndianOrE164Phone(String normalized) {
  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(normalized);
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth}) : _authOverride = auth;

  final FirebaseAuth? _authOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  @override
  Stream<AuthSession?> authStateChanges() {
    try {
      return _auth.authStateChanges().map(_toSession);
    } catch (_) {
      return Stream.value(null);
    }
  }

  @override
  AuthSession? get currentSession {
    try {
      return _toSession(_auth.currentUser);
    } catch (_) {
      return null;
    }
  }

  AuthSession? _toSession(User? user) {
    if (user == null) return null;
    return AuthSession(
      uid: user.uid,
      phone: user.phoneNumber ?? '',
    );
  }

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function() onAutoVerified,
    required void Function(AuthFailure failure) onFailed,
  }) async {
    final normalized = normalizePhoneNumber(phoneNumber);
    if (!isValidIndianOrE164Phone(normalized)) {
      onFailed(const AuthFailure(AuthFailureCode.invalidPhone));
      return;
    }

    if (!FirebaseInit.isInitialized) {
      onFailed(const AuthFailure(AuthFailureCode.firebaseNotConfigured));
      return;
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: normalized,
        timeout: const Duration(seconds: 60),
        forceResendingToken: forceResendingToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
            onAutoVerified();
          } on FirebaseAuthException catch (e) {
            onFailed(AuthFailure(_mapCode(e.code), e.message));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onFailed(AuthFailure(_mapCode(e.code), e.message));
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } on FirebaseAuthException catch (e) {
      onFailed(AuthFailure(_mapCode(e.code), e.message));
    } catch (e) {
      onFailed(AuthFailure(AuthFailureCode.unknown, e.toString()));
    }
  }

  @override
  Future<AuthSession> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    if (!RegExp(r'^\d{6}$').hasMatch(smsCode)) {
      throw const AuthFailure(AuthFailureCode.invalidOtp);
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(credential);
      final session = _toSession(result.user);
      if (session == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      return session;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapCode(e.code), e.message);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Ignore if Firebase is not initialized in local preview/tests.
    }
  }

  AuthFailureCode _mapCode(String code) {
    return switch (code) {
      'invalid-phone-number' => AuthFailureCode.invalidPhone,
      'invalid-verification-code' => AuthFailureCode.invalidOtp,
      'too-many-requests' || 'quota-exceeded' => AuthFailureCode.tooManyRequests,
      'network-request-failed' => AuthFailureCode.networkError,
      'session-expired' || 'invalid-verification-id' =>
        AuthFailureCode.sessionExpired,
      _ => AuthFailureCode.unknown,
    };
  }
}


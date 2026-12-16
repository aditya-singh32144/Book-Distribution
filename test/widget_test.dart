import 'dart:async';
import 'dart:typed_data';

import 'package:book_distribution/app.dart';
import 'package:book_distribution/core/constants/user_role.dart';
import 'package:book_distribution/core/l10n/locale_provider.dart';
import 'package:book_distribution/core/theme/app_colors.dart';
import 'package:book_distribution/features/auth/data/auth_repository.dart';
import 'package:book_distribution/features/auth/data/user_repository.dart';
import 'package:book_distribution/features/auth/domain/app_user.dart';
import 'package:book_distribution/features/auth/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthSession?>.broadcast();
  AuthSession? _session;

  @override
  Stream<AuthSession?> authStateChanges() async* {
    yield _session;
    yield* _controller.stream;
  }

  @override
  AuthSession? get currentSession => _session;

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function() onAutoVerified,
    required void Function(AuthFailure failure) onFailed,
  }) async {
    onCodeSent('ver-123', 1);
  }

  @override
  Future<AuthSession> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    _session = const AuthSession(uid: 'uid-1', phone: '+919876543210');
    _controller.add(_session);
    return _session!;
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _controller.add(null);
  }
}

class _FakeUserRepository implements UserRepository {
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  Stream<AppUser?> watchUser(String uid) async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Stream<List<AppUser>> watchCentreUsers(String centreId) async* {
    yield _user == null ? const [] : [_user!];
  }

  @override
  Future<AppUser> createCentreAndAdmin({
    required String uid,
    required String phone,
    required String name,
    required String centreName,
    Uint8List? photoBytes,
  }) async {
    _user = AppUser(
      uid: uid,
      name: name,
      phone: phone,
      role: UserRole.admin,
      centreId: 'centre-1',
      active: true,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> joinCentreAsDevotee({
    required String uid,
    required String phone,
    required String name,
    required String centreCode,
    Uint8List? photoBytes,
  }) async {
    _user = AppUser(
      uid: uid,
      name: name,
      phone: phone,
      role: UserRole.devotee,
      centreId: 'centre-1',
      active: true,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> updateProfile({
    required AppUser currentUser,
    required String name,
    Uint8List? photoBytes,
  }) async {
    _user = currentUser.copyWith(name: name);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> updateMemberRoleAndStatus({
    required String centreId,
    required String targetUid,
    UserRole? newRole,
    bool? newActive,
  }) async {}
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Full auth flow: splash -> phone OTP -> create centre -> admin home -> settings',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final fakeAuth = _FakeAuthRepository();
    final fakeUsers = _FakeUserRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(fakeAuth),
          userRepositoryProvider.overrideWithValue(fakeUsers),
        ],
        child: const BookDistributionApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
    expect(materialApp.darkTheme, isNull);
    expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.creamBackground);

    // Default Hindi title on splash
    expect(find.text('पुस्तक वितरण'), findsOneWidget);

    // Advance past splash auto-navigation timer -> /login
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    // Enter 10-digit phone and tap Send OTP
    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.tap(find.text('ओटीपी भेजें'));
    await tester.pumpAndSettle();

    // 6 OTP boxes + 30s resend timer
    expect(find.byType(TextField), findsNWidgets(6));
    expect(find.text('30 सेकंड में पुनः भेजें'), findsOneWidget);

    // Enter 6-digit OTP
    final otpFields = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(otpFields.at(i), '${i + 1}');
    }
    await tester.tap(find.text('ओटीपी सत्यापित करें'));
    await tester.pumpAndSettle();

    // Redirected to Profile Setup
    expect(find.text('आपका परिचय'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Demo Admin');
    await tester.tap(find.text('नया केंद्र बनाएं'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Demo Centre');
    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();

    // Redirected to Admin Home with greeting from users/{uid}.name
    expect(find.text('हरे कृष्ण 🙏, Demo Admin'), findsOneWidget);

    // Open Settings and switch to English
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('360dp wide screen with 1.4x Hindi text renders without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    final fakeAuth = _FakeAuthRepository();
    final fakeUsers = _FakeUserRepository();

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
            userRepositoryProvider.overrideWithValue(fakeUsers),
          ],
          child: const BookDistributionApp(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('ओटीपी भेजें'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

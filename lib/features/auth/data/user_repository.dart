import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../core/constants/user_role.dart';
import '../domain/app_user.dart';
import '../domain/centre.dart';
import '../domain/role_guard.dart';

enum UserFailureCode {
  centreNotFound,
  lastAdminProtected,
  firebaseNotConfigured,
  unknown,
}

class UserFailure implements Exception {
  const UserFailure(this.code, [this.message]);

  final UserFailureCode code;
  final String? message;
}

abstract class UserRepository {
  Stream<AppUser?> watchUser(String uid);

  Stream<List<AppUser>> watchCentreUsers(String centreId);

  Future<AppUser> createCentreAndAdmin({
    required String uid,
    required String phone,
    required String name,
    required String centreName,
    Uint8List? photoBytes,
  });

  Future<AppUser> joinCentreAsDevotee({
    required String uid,
    required String phone,
    required String name,
    required String centreCode,
    Uint8List? photoBytes,
  });

  Future<AppUser> updateProfile({
    required AppUser currentUser,
    required String name,
    Uint8List? photoBytes,
  });

  Future<void> updateMemberRoleAndStatus({
    required String centreId,
    required String targetUid,
    UserRole? newRole,
    bool? newActive,
  });
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestoreOverride = firestore,
        _storageOverride = storage;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> get _centresRef =>
      _db.collection('centres');

  @override
  Stream<AppUser?> watchUser(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    try {
      return _usersRef.doc(uid).snapshots().map((snap) {
        if (!snap.exists) return null;
        return AppUser.fromFirestore(snap);
      });
    } catch (_) {
      return Stream.value(null);
    }
  }

  @override
  Stream<List<AppUser>> watchCentreUsers(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    try {
      return _usersRef
          .where('centreId', isEqualTo: centreId)
          .where('active', isEqualTo: true)
          .snapshots()
          .map((snap) => snap.docs.map(AppUser.fromFirestore).toList());
    } catch (_) {
      return Stream.value(const []);
    }
  }

  Future<String?> _uploadProfilePhoto(String uid, Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) return null;
    final ref = _storage.ref().child('users/$uid/profile.jpg');
    await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }

  @override
  Future<AppUser> createCentreAndAdmin({
    required String uid,
    required String phone,
    required String name,
    required String centreName,
    Uint8List? photoBytes,
  }) async {
    try {
      final photoUrl = await _uploadProfilePhoto(uid, photoBytes);
      final centreDoc = _centresRef.doc();
      final centreCode = Centre.generateCode();

      final centre = Centre(
        id: centreDoc.id,
        name: centreName.trim(),
        code: centreCode,
      );

      final user = AppUser(
        uid: uid,
        name: name.trim(),
        phone: phone.trim(),
        role: UserRole.admin,
        centreId: centreDoc.id,
        teamId: null,
        photoUrl: photoUrl,
        active: true,
      );

      final batch = _db.batch();
      batch.set(centreDoc, centre.toFirestore(includeCreatedAt: true));
      batch.set(_usersRef.doc(uid), user.toFirestore(includeCreatedAt: true));
      await batch.commit();

      return user;
    } catch (e) {
      throw UserFailure(UserFailureCode.unknown, e.toString());
    }
  }

  @override
  Future<AppUser> joinCentreAsDevotee({
    required String uid,
    required String phone,
    required String name,
    required String centreCode,
    Uint8List? photoBytes,
  }) async {
    final normalizedCode = centreCode.trim().toUpperCase();
    try {
      final query = await _centresRef
          .where('code', isEqualTo: normalizedCode)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw const UserFailure(UserFailureCode.centreNotFound);
      }

      final centreId = query.docs.first.id;
      final photoUrl = await _uploadProfilePhoto(uid, photoBytes);

      final user = AppUser(
        uid: uid,
        name: name.trim(),
        phone: phone.trim(),
        role: UserRole.devotee,
        centreId: centreId,
        teamId: null,
        photoUrl: photoUrl,
        active: true,
      );

      await _usersRef.doc(uid).set(user.toFirestore(includeCreatedAt: true));
      return user;
    } on UserFailure {
      rethrow;
    } catch (e) {
      throw UserFailure(UserFailureCode.unknown, e.toString());
    }
  }

  @override
  Future<AppUser> updateProfile({
    required AppUser currentUser,
    required String name,
    Uint8List? photoBytes,
  }) async {
    try {
      final uploadedUrl = await _uploadProfilePhoto(currentUser.uid, photoBytes);
      final updated = currentUser.copyWith(
        name: name.trim(),
        photoUrl: uploadedUrl ?? currentUser.photoUrl,
      );
      await _usersRef.doc(currentUser.uid).update({
        'name': updated.name,
        'photoUrl': ?uploadedUrl,
      });
      return updated;
    } catch (e) {
      throw UserFailure(UserFailureCode.unknown, e.toString());
    }
  }

  @override
  Future<void> updateMemberRoleAndStatus({
    required String centreId,
    required String targetUid,
    UserRole? newRole,
    bool? newActive,
  }) async {
    final centreSnap =
        await _usersRef.where('centreId', isEqualTo: centreId).get();
    final centreUsers = centreSnap.docs.map(AppUser.fromFirestore).toList();

    final allowed = RoleGuard.canModifyMember(
      centreUsers: centreUsers,
      targetUid: targetUid,
      newRole: newRole,
      newActive: newActive,
    );
    if (!allowed) {
      throw const UserFailure(UserFailureCode.lastAdminProtected);
    }

    await _usersRef.doc(targetUid).update({
      if (newRole != null) 'role': newRole.firestoreValue,
      'active': ?newActive,
    });
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/app_user.dart';
import '../../auth/providers/auth_providers.dart';
import '../domain/admin_models.dart';

class AdminRepository {
  AdminRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  Stream<List<AppUser>> watchAllCentreUsers(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _db
        .collection('users')
        .where('centreId', isEqualTo: centreId)
        .snapshots()
        .map((snap) => snap.docs.map(AppUser.fromFirestore).toList());
  }

  Stream<List<SankirtanTeam>> watchTeams(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _db
        .collection('teams')
        .where('centreId', isEqualTo: centreId)
        .snapshots()
        .map((snap) => snap.docs.map(SankirtanTeam.fromFirestore).toList());
  }

  Future<void> createTeam({
    required String centreId,
    required String name,
    String? leaderUid,
    List<String> memberUids = const [],
  }) async {
    final teamName = name.trim();
    if (teamName.isEmpty) return;

    final batch = _db.batch();
    final teamDoc = _db.collection('teams').doc();
    batch.set(
      teamDoc,
      SankirtanTeam(
        id: teamDoc.id,
        centreId: centreId,
        name: teamName,
        leaderUid: leaderUid,
      ).toMap(),
    );

    if (leaderUid != null) {
      batch.update(_db.collection('users').doc(leaderUid), {'teamId': teamName});
    }
    for (final uid in memberUids) {
      batch.update(_db.collection('users').doc(uid), {'teamId': teamName});
    }
    await batch.commit();
  }

  Future<void> assignUserTeam({
    required String uid,
    required String? teamName,
  }) async {
    await _db.collection('users').doc(uid).update({
      'teamId': (teamName?.trim().isEmpty ?? true) ? null : teamName!.trim(),
    });
  }

  Future<void> setPersonalDailyTarget({
    required String uid,
    required int? target,
  }) async {
    await _db.collection('users').doc(uid).update({
      'personalDailyTarget': target,
    });
  }

  Future<void> updateCentreSettings({
    required String centreId,
    required String name,
    required int? dailyTarget,
    required int lowStockDefault,
    required int largeEntryThreshold,
    bool? eveningReminderEnabled,
    bool? morningReminderEnabled,
  }) async {
    await _db.collection('centres').doc(centreId).update({
      'name': name.trim(),
      'dailyTarget': dailyTarget,
      'lowStockDefault': lowStockDefault,
      'largeEntryThreshold': largeEntryThreshold,
      'eveningReminderEnabled': ?eveningReminderEnabled,
      'morningReminderEnabled': ?morningReminderEnabled,
    });
  }
}

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

final allCentreUsersProvider = StreamProvider<List<AppUser>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(adminRepositoryProvider).watchAllCentreUsers(centreId);
});

final centreTeamsProvider = StreamProvider<List<SankirtanTeam>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(adminRepositoryProvider).watchTeams(centreId);
});


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../domain/announcement.dart';

class AnnouncementRepository {
  AnnouncementRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('announcements');

  Stream<List<Announcement>> watchCentreAnnouncements(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(Announcement.fromFirestore).toList());
  }

  Future<String> createAnnouncement({
    required String centreId,
    required String title,
    required String message,
    required AnnouncementAudience audience,
    String? teamId,
    List<String> targetUids = const [],
    required String createdByUid,
    required String createdByName,
  }) async {
    final doc = _ref.doc();
    await doc.set(
      Announcement(
        id: doc.id,
        centreId: centreId,
        title: title.trim(),
        message: message.trim(),
        audience: audience,
        teamId: teamId,
        targetUids: targetUids,
        readBy: [createdByUid],
        createdByUid: createdByUid,
        createdByName: createdByName,
      ).toMap(),
    );
    return doc.id;
  }

  Future<void> markAsRead({
    required String announcementId,
    required String uid,
  }) async {
    await _ref.doc(announcementId).update({
      'readBy': FieldValue.arrayUnion([uid]),
    });
  }
}

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository();
});

final inboxAnnouncementsProvider = StreamProvider<List<Announcement>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(announcementRepositoryProvider)
      .watchCentreAnnouncements(user.centreId)
      .map(
        (list) => list
            .where((a) => a.isVisibleTo(uid: user.uid, userTeamId: user.teamId))
            .toList(),
      );
});

final unreadAnnouncementsCountProvider = Provider<int>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  final items = ref.watch(inboxAnnouncementsProvider).asData?.value ?? const [];
  if (user == null) return 0;
  return items.where((a) => a.isUnreadBy(user.uid)).length;
});


import 'package:cloud_firestore/cloud_firestore.dart';

enum AnnouncementAudience {
  all('all'),
  team('team'),
  selected('selected');

  const AnnouncementAudience(this.firestoreValue);

  final String firestoreValue;

  static AnnouncementAudience fromString(String? value) {
    return AnnouncementAudience.values.firstWhere(
      (a) => a.firestoreValue == value,
      orElse: () => AnnouncementAudience.all,
    );
  }
}

/// Announcement stored at `announcements/{id}`.
class Announcement {
  const Announcement({
    required this.id,
    required this.centreId,
    required this.title,
    required this.message,
    required this.audience,
    this.teamId,
    this.targetUids = const [],
    this.readBy = const [],
    required this.createdByUid,
    required this.createdByName,
    this.createdAt,
  });

  final String id;
  final String centreId;
  final String title;
  final String message;
  final AnnouncementAudience audience;
  final String? teamId;
  final List<String> targetUids;
  final List<String> readBy;
  final String createdByUid;
  final String createdByName;
  final DateTime? createdAt;

  bool isVisibleTo({required String uid, String? userTeamId}) {
    return switch (audience) {
      AnnouncementAudience.all => true,
      AnnouncementAudience.team =>
        teamId != null && teamId!.isNotEmpty && userTeamId == teamId,
      AnnouncementAudience.selected => targetUids.contains(uid),
    };
  }

  bool isUnreadBy(String uid) => !readBy.contains(uid);

  factory Announcement.fromMap(String id, Map<String, dynamic> data) {
    final rawCreatedAt = data['createdAt'];
    return Announcement(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      message: (data['message'] as String?) ?? '',
      audience: AnnouncementAudience.fromString(data['audience'] as String?),
      teamId: data['teamId'] as String?,
      targetUids: List<String>.from(data['targetUids'] as List? ?? const []),
      readBy: List<String>.from(data['readBy'] as List? ?? const []),
      createdByUid: (data['createdByUid'] as String?) ?? '',
      createdByName: (data['createdByName'] as String?) ?? '',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  factory Announcement.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return Announcement.fromMap(
      doc.id,
      doc.data() ?? const <String, dynamic>{},
    );
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = true}) {
    return <String, dynamic>{
      'centreId': centreId,
      'title': title,
      'message': message,
      'audience': audience.firestoreValue,
      'teamId': teamId,
      'targetUids': targetUids,
      'readBy': readBy,
      'createdByUid': createdByUid,
      'createdByName': createdByName,
      'createdAt': includeServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
    };
  }
}


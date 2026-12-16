import 'package:cloud_firestore/cloud_firestore.dart';

/// Team document stored at `teams/{teamId}`.
class SankirtanTeam {
  const SankirtanTeam({
    required this.id,
    required this.centreId,
    required this.name,
    this.leaderUid,
  });

  final String id;
  final String centreId;
  final String name;
  final String? leaderUid;

  factory SankirtanTeam.fromMap(String id, Map<String, dynamic> data) {
    return SankirtanTeam(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      leaderUid: data['leaderUid'] as String?,
    );
  }

  factory SankirtanTeam.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return SankirtanTeam.fromMap(
      doc.id,
      doc.data() ?? const <String, dynamic>{},
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'centreId': centreId,
      'name': name,
      'leaderUid': leaderUid,
    };
  }
}

/// Audit log record stored at `auditLogs/{id}`.
class AuditLog {
  const AuditLog({
    required this.id,
    required this.centreId,
    required this.whoUid,
    required this.whoName,
    required this.what,
    required this.before,
    required this.after,
    this.when,
  });

  final String id;
  final String centreId;
  final String whoUid;
  final String whoName;
  final String what;
  final Map<String, dynamic> before;
  final Map<String, dynamic> after;
  final DateTime? when;

  Map<String, dynamic> toMap({bool includeServerTimestamp = true}) {
    return <String, dynamic>{
      'centreId': centreId,
      'whoUid': whoUid,
      'whoName': whoName,
      'what': what,
      'before': before,
      'after': after,
      'when': includeServerTimestamp
          ? FieldValue.serverTimestamp()
          : (when != null ? Timestamp.fromDate(when!) : null),
    };
  }
}


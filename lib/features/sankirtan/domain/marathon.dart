import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';

/// Marathon event stored at `marathons/{id}`.
class Marathon {
  const Marathon({
    required this.id,
    required this.centreId,
    required this.name,
    required this.startDateKey,
    required this.endDateKey,
    this.centreTarget,
    this.perDevoteeTarget,
    required this.active,
  });

  final String id;
  final String centreId;
  final String name;
  final String startDateKey;
  final String endDateKey;
  final int? centreTarget;
  final int? perDevoteeTarget;
  final bool active;

  /// Days remaining inclusive of today (IST). Returns 0 if already ended.
  int daysRemaining({DateTime? referenceNow}) {
    final todayKey = IstDateHelper.dateKey(referenceNow ?? DateTime.now());
    if (todayKey.compareTo(endDateKey) > 0) return 0;
    final today = DateTime.tryParse(todayKey);
    final end = DateTime.tryParse(endDateKey);
    if (today == null || end == null) return 0;
    return (end.difference(today).inDays + 1).clamp(0, 9999);
  }

  bool isEnded({DateTime? referenceNow}) {
    final todayKey = IstDateHelper.dateKey(referenceNow ?? DateTime.now());
    return todayKey.compareTo(endDateKey) > 0;
  }

  factory Marathon.fromMap(String id, Map<String, dynamic> data) {
    return Marathon(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      startDateKey: (data['startDateKey'] as String?) ?? '',
      endDateKey: (data['endDateKey'] as String?) ?? '',
      centreTarget: (data['centreTarget'] as num?)?.toInt(),
      perDevoteeTarget: (data['perDevoteeTarget'] as num?)?.toInt(),
      active: data['active'] as bool? ?? false,
    );
  }

  factory Marathon.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return Marathon.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'centreId': centreId,
      'name': name,
      'startDateKey': startDateKey,
      'endDateKey': endDateKey,
      'centreTarget': ?centreTarget,
      'perDevoteeTarget': ?perDevoteeTarget,
      'active': active,
    };
  }
}

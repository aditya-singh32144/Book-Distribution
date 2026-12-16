import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/daily_stat.dart';

/// Repository for `dailyStats/{dateKey_devoteeId}`.
class DailyStatRepository {
  DailyStatRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('dailyStats');

  Stream<List<DailyStat>> watchLeaderboardForDate(
    String centreId,
    String dateKey,
  ) {
    if (centreId.isEmpty || dateKey.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('dateKey', isEqualTo: dateKey)
        .orderBy('books', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DailyStat.fromFirestore).toList());
  }

  Stream<List<DailyStat>> watchStatsInRange(
    String centreId,
    String startDateKey,
    String endDateKey,
  ) {
    if (centreId.isEmpty || startDateKey.isEmpty || endDateKey.isEmpty) {
      return Stream.value(const []);
    }
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('dateKey', isGreaterThanOrEqualTo: startDateKey)
        .where('dateKey', isLessThanOrEqualTo: endDateKey)
        .snapshots()
        .map((snap) => snap.docs.map(DailyStat.fromFirestore).toList());
  }

  Future<List<DailyStat>> fetchStatsForDate(
    String centreId,
    String dateKey,
  ) async {
    if (centreId.isEmpty || dateKey.isEmpty) return const [];
    final snap = await _ref
        .where('centreId', isEqualTo: centreId)
        .where('dateKey', isEqualTo: dateKey)
        .orderBy('books', descending: true)
        .get();
    return snap.docs.map(DailyStat.fromFirestore).toList();
  }
}


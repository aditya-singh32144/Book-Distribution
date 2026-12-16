import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/marathon.dart';

/// Repository for `marathons/{id}`.
class MarathonRepository {
  MarathonRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('marathons');

  Stream<Marathon?> watchActiveMarathon(String centreId) {
    if (centreId.isEmpty) return Stream.value(null);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('active', isEqualTo: true)
        .limit(1)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.isEmpty ? null : Marathon.fromFirestore(snap.docs.first),
        );
  }

  Stream<List<Marathon>> watchCentreMarathons(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .snapshots()
        .map((snap) => snap.docs.map(Marathon.fromFirestore).toList());
  }

  /// Creates a new active marathon and deactivates any previously active one
  /// so only one marathon is active at a time.
  Future<String> createMarathon({
    required String centreId,
    required String name,
    required String startDateKey,
    required String endDateKey,
    int? centreTarget,
    int? perDevoteeTarget,
  }) async {
    final existingActive = await _ref
        .where('centreId', isEqualTo: centreId)
        .where('active', isEqualTo: true)
        .get();

    final batch = _db.batch();
    for (final doc in existingActive.docs) {
      batch.update(doc.reference, {'active': false});
    }

    final newDoc = _ref.doc();
    batch.set(
      newDoc,
      Marathon(
        id: newDoc.id,
        centreId: centreId,
        name: name.trim(),
        startDateKey: startDateKey,
        endDateKey: endDateKey,
        centreTarget: centreTarget,
        perDevoteeTarget: perDevoteeTarget,
        active: true,
      ).toMap(),
    );

    await batch.commit();
    return newDoc.id;
  }

  Future<void> completeMarathon(String marathonId) async {
    await _ref.doc(marathonId).update({'active': false});
  }
}

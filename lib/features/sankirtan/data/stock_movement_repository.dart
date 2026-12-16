import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/stock_movement.dart';

/// Repository for `stockMovements/{id}`.
class StockMovementRepository {
  StockMovementRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('stockMovements');

  Stream<List<StockMovement>> watchRecentMovements(
    String centreId, {
    int limit = 50,
  }) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(StockMovement.fromFirestore).toList());
  }

  Stream<List<StockMovement>> watchBookMovements(
    String centreId,
    String bookId, {
    int limit = 40,
  }) {
    if (centreId.isEmpty || bookId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('bookId', isEqualTo: bookId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(StockMovement.fromFirestore).toList());
  }

  Future<void> addMovement(StockMovement movement) async {
    final doc = movement.id.isEmpty ? _ref.doc() : _ref.doc(movement.id);
    await doc.set(movement.toMap(includeServerTimestamp: true));
  }
}


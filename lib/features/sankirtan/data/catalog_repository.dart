import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/catalog_book.dart';
import 'catalog_seed.dart';

/// Repository for `catalog/{bookId}`.
class CatalogRepository {
  CatalogRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('catalog');

  Stream<List<CatalogBook>> watchActiveCatalog(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('active', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) => snap.docs.map(CatalogBook.fromFirestore).toList());
  }

  Future<List<CatalogBook>> fetchActiveCatalog(String centreId) async {
    if (centreId.isEmpty) return const [];
    final snap = await _ref
        .where('centreId', isEqualTo: centreId)
        .where('active', isEqualTo: true)
        .orderBy('sortOrder')
        .get();
    return snap.docs.map(CatalogBook.fromFirestore).toList();
  }

  /// Idempotent admin-only seed: safe to run multiple times without duplicates.
  Future<int> seedCatalog(String centreId) async {
    final books = CatalogSeed.buildForCentre(centreId);
    final batch = _db.batch();
    for (final book in books) {
      batch.set(_ref.doc(book.id), book.toMap(), SetOptions(merge: true));
    }
    await batch.commit();
    return books.length;
  }
}


import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/book_issue.dart';

/// Repository for `issues/{id}`.
class IssueRepository {
  IssueRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('issues');

  Stream<List<BookIssue>> watchOpenIssues(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('status', isEqualTo: IssueStatus.open.firestoreValue)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BookIssue.fromFirestore).toList());
  }

  Stream<List<BookIssue>> watchDevoteeIssues(
    String centreId,
    String devoteeId,
  ) {
    if (centreId.isEmpty || devoteeId.isEmpty) return Stream.value(const []);
    return _ref
        .where('centreId', isEqualTo: centreId)
        .where('devoteeId', isEqualTo: devoteeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BookIssue.fromFirestore).toList());
  }

  Future<String> createIssue({
    required String centreId,
    required String devoteeId,
    required String bookId,
    required int qtyIssued,
  }) async {
    final doc = _ref.doc();
    final issue = BookIssue(
      id: doc.id,
      centreId: centreId,
      devoteeId: devoteeId,
      bookId: bookId,
      qtyIssued: qtyIssued,
      qtyReturned: 0,
      qtySold: 0,
      status: IssueStatus.open,
    );
    await doc.set(issue.toMap(includeServerTimestamp: true));
    return doc.id;
  }

  Future<void> recordReturnOrSale({
    required String issueId,
    int addReturned = 0,
    int addSold = 0,
  }) async {
    final docRef = _ref.doc(issueId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists) return;
      final current = BookIssue.fromFirestore(snap);
      final nextReturned = current.qtyReturned + addReturned;
      final nextSold = current.qtySold + addSold;
      final nextStatus = (nextReturned + nextSold) >= current.qtyIssued
          ? IssueStatus.closed
          : IssueStatus.open;

      tx.update(docRef, {
        'qtyReturned': nextReturned,
        'qtySold': nextSold,
        'status': nextStatus.firestoreValue,
      });
    });
  }
}


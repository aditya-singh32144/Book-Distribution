import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/book_issue.dart';
import '../domain/stock_item.dart';
import '../domain/stock_movement.dart';

enum StockFailureCode {
  insufficientStock,
  invalidQuantity,
  reasonRequired,
  mismatchTotals,
  offlineRequired,
  permissionDenied,
  unknown,
}

class StockFailure implements Exception {
  const StockFailure(this.code, [this.message]);

  final StockFailureCode code;
  final String? message;
}

/// Pure stock transition helpers that guarantee stock never goes negative.
abstract final class StockGuard {
  static StockItem applyReceive(StockItem current, int qty) {
    if (qty <= 0) throw const StockFailure(StockFailureCode.invalidQuantity);
    final nextTotal = current.total + qty;
    return StockItem(
      bookId: current.bookId,
      centreId: current.centreId,
      total: nextTotal,
      issued: current.issued,
      available: nextTotal - current.issued,
      lowThreshold: current.lowThreshold,
    );
  }

  static StockItem applyAdjust(StockItem current, int delta) {
    if (delta == 0) throw const StockFailure(StockFailureCode.invalidQuantity);
    final nextTotal = current.total + delta;
    if (nextTotal < current.issued || nextTotal < 0) {
      throw const StockFailure(StockFailureCode.insufficientStock);
    }
    return StockItem(
      bookId: current.bookId,
      centreId: current.centreId,
      total: nextTotal,
      issued: current.issued,
      available: nextTotal - current.issued,
      lowThreshold: current.lowThreshold,
    );
  }

  static StockItem applyIssue(StockItem current, int qty) {
    if (qty <= 0) throw const StockFailure(StockFailureCode.invalidQuantity);
    if (current.available < qty) {
      throw const StockFailure(StockFailureCode.insufficientStock);
    }
    final nextIssued = current.issued + qty;
    return StockItem(
      bookId: current.bookId,
      centreId: current.centreId,
      total: current.total,
      issued: nextIssued,
      available: current.total - nextIssued,
      lowThreshold: current.lowThreshold,
    );
  }

  static StockItem applyReturn(
    StockItem current, {
    required int qtyReturned,
    required int qtySold,
  }) {
    if (qtyReturned < 0 || qtySold < 0) {
      throw const StockFailure(StockFailureCode.invalidQuantity);
    }
    final nextTotal = (current.total - qtySold).clamp(0, 1 << 30);
    final nextIssued =
        (current.issued - qtyReturned - qtySold).clamp(0, nextTotal);
    return StockItem(
      bookId: current.bookId,
      centreId: current.centreId,
      total: nextTotal,
      issued: nextIssued,
      available: nextTotal - nextIssued,
      lowThreshold: current.lowThreshold,
    );
  }
}

/// Repository for `stock/{bookId}` with atomic Firestore transactions.
class StockRepository {
  StockRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _stockRef =>
      _db.collection('stock');

  CollectionReference<Map<String, dynamic>> get _movementsRef =>
      _db.collection('stockMovements');

  CollectionReference<Map<String, dynamic>> get _issuesRef =>
      _db.collection('issues');

  Future<void> _requireOnline() async {
    try {
      final result = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 2));
      if (result.isEmpty || result.first.rawAddress.isEmpty) {
        throw const StockFailure(StockFailureCode.offlineRequired);
      }
    } on StockFailure {
      rethrow;
    } catch (_) {
      throw const StockFailure(StockFailureCode.offlineRequired);
    }
  }

  StockFailure _mapFirebaseException(FirebaseException e) {
    return switch (e.code) {
      'unavailable' => const StockFailure(StockFailureCode.offlineRequired),
      'permission-denied' =>
        const StockFailure(StockFailureCode.permissionDenied),
      _ => StockFailure(StockFailureCode.unknown, e.message),
    };
  }

  Stream<List<StockItem>> watchCentreStock(String centreId) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _stockRef
        .where('centreId', isEqualTo: centreId)
        .snapshots()
        .map((snap) => snap.docs.map(StockItem.fromFirestore).toList());
  }

  /// Receives stock (`Stock aaya`) inside a transaction and returns the
  /// created `movementId` so it can be undone within 10 seconds.
  Future<String> receiveStock({
    required String centreId,
    required String bookId,
    required int qty,
    required String byUid,
    String note = '',
    int lowThreshold = 10,
  }) async {
    if (qty <= 0) throw const StockFailure(StockFailureCode.invalidQuantity);
    await _requireOnline();

    final stockDoc = _stockRef.doc(bookId);
    final movementDoc = _movementsRef.doc();

    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(stockDoc);
        final current = snap.exists
            ? StockItem.fromFirestore(snap)
            : StockItem(
                bookId: bookId,
                centreId: centreId,
                total: 0,
                issued: 0,
                available: 0,
                lowThreshold: lowThreshold,
              );

        tx.set(stockDoc, StockGuard.applyReceive(current, qty).toMap());

        tx.set(
          movementDoc,
          StockMovement(
            id: movementDoc.id,
            centreId: centreId,
            bookId: bookId,
            type: StockMovementType.receive,
            qty: qty,
            byUid: byUid,
            note: note.trim(),
          ).toMap(includeServerTimestamp: true),
        );
      });
    } on StockFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }

    return movementDoc.id;
  }

  /// Undoes a recent `receiveStock` inside a transaction if stock remains >= qty.
  Future<void> undoReceiveStock({
    required String centreId,
    required String bookId,
    required String movementId,
    required int qty,
  }) async {
    if (qty <= 0) return;

    final stockDoc = _stockRef.doc(bookId);
    final movementDoc = _movementsRef.doc(movementId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(stockDoc);
      if (!snap.exists) return;
      final current = StockItem.fromFirestore(snap);
      if (current.available < qty) {
        throw const StockFailure(StockFailureCode.insufficientStock);
      }

      final nextTotal = current.total - qty;
      tx.set(
        stockDoc,
        StockItem(
          bookId: bookId,
          centreId: centreId,
          total: nextTotal,
          issued: current.issued,
          available: nextTotal - current.issued,
          lowThreshold: current.lowThreshold,
        ).toMap(),
      );
      tx.delete(movementDoc);
    });
  }

  /// Adjusts total stock by [delta] (+ or -) with a mandatory [reason].
  Future<void> adjustStock({
    required String centreId,
    required String bookId,
    required int delta,
    required String byUid,
    required String reason,
    int lowThreshold = 10,
  }) async {
    if (delta == 0) throw const StockFailure(StockFailureCode.invalidQuantity);
    if (reason.trim().isEmpty) {
      throw const StockFailure(StockFailureCode.reasonRequired);
    }
    await _requireOnline();

    final stockDoc = _stockRef.doc(bookId);
    final movementDoc = _movementsRef.doc();

    try {
      await _db.runTransaction((tx) async {
      final snap = await tx.get(stockDoc);
      final current = snap.exists
          ? StockItem.fromFirestore(snap)
          : StockItem(
              bookId: bookId,
              centreId: centreId,
              total: 0,
              issued: 0,
              available: 0,
              lowThreshold: lowThreshold,
            );

      final nextTotal = current.total + delta;
      if (nextTotal < current.issued || nextTotal < 0) {
        throw const StockFailure(StockFailureCode.insufficientStock);
      }

      tx.set(
        stockDoc,
        StockItem(
          bookId: bookId,
          centreId: centreId,
          total: nextTotal,
          issued: current.issued,
          available: nextTotal - current.issued,
          lowThreshold: current.lowThreshold,
        ).toMap(),
      );

      tx.set(
        movementDoc,
        StockMovement(
          id: movementDoc.id,
          centreId: centreId,
          bookId: bookId,
          type: StockMovementType.adjust,
          qty: delta,
          byUid: byUid,
          note: reason.trim(),
        ).toMap(includeServerTimestamp: true),
      );
    });
    } on StockFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  /// Issues one or more books to [devoteeId] atomically.
  /// Never allows `available` to go negative.
  Future<void> issueBooks({
    required String centreId,
    required String devoteeId,
    required String byUid,
    required List<({String bookId, int qty})> items,
  }) async {
    if (items.isEmpty) throw const StockFailure(StockFailureCode.invalidQuantity);
    for (final item in items) {
      if (item.qty <= 0) {
        throw const StockFailure(StockFailureCode.invalidQuantity);
      }
    }
    await _requireOnline();

    try {
      await _db.runTransaction((tx) async {
      final snapshots = <String, StockItem>{};
      for (final item in items) {
        final snap = await tx.get(_stockRef.doc(item.bookId));
        final current = snap.exists
            ? StockItem.fromFirestore(snap)
            : StockItem(
                bookId: item.bookId,
                centreId: centreId,
                total: 0,
                issued: 0,
                available: 0,
              );
        if (current.available < item.qty) {
          throw const StockFailure(StockFailureCode.insufficientStock);
        }
        snapshots[item.bookId] = current;
      }

      for (final item in items) {
        final current = snapshots[item.bookId]!;
        final nextIssued = current.issued + item.qty;
        tx.set(
          _stockRef.doc(item.bookId),
          StockItem(
            bookId: item.bookId,
            centreId: centreId,
            total: current.total,
            issued: nextIssued,
            available: current.total - nextIssued,
            lowThreshold: current.lowThreshold,
          ).toMap(),
        );

        final issueDoc = _issuesRef.doc();
        tx.set(
          issueDoc,
          BookIssue(
            id: issueDoc.id,
            centreId: centreId,
            devoteeId: devoteeId,
            bookId: item.bookId,
            qtyIssued: item.qty,
            qtyReturned: 0,
            qtySold: 0,
            status: IssueStatus.open,
          ).toMap(includeServerTimestamp: true),
        );

        final movDoc = _movementsRef.doc();
        tx.set(
          movDoc,
          StockMovement(
            id: movDoc.id,
            centreId: centreId,
            bookId: item.bookId,
            type: StockMovementType.issue,
            qty: item.qty,
            devoteeId: devoteeId,
            byUid: byUid,
            note: '',
          ).toMap(includeServerTimestamp: true),
        );
      }
    });
    } on StockFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  /// Processes returns & sales for open issues atomically.
  /// Enforces `qtyReturned + qtySold == qtyPending` per line.
  Future<void> returnIssues({
    required String centreId,
    required String devoteeId,
    required String byUid,
    required List<
            ({String issueId, String bookId, int qtyReturned, int qtySold})>
        lines,
  }) async {
    if (lines.isEmpty) return;
    await _requireOnline();

    try {
      await _db.runTransaction((tx) async {
      final issueSnaps = <String, BookIssue>{};
      final stockSnaps = <String, StockItem>{};

      for (final line in lines) {
        final iSnap = await tx.get(_issuesRef.doc(line.issueId));
        if (!iSnap.exists) continue;
        final issue = BookIssue.fromFirestore(iSnap);
        if (line.qtyReturned < 0 ||
            line.qtySold < 0 ||
            (line.qtyReturned + line.qtySold) != issue.qtyPending) {
          throw const StockFailure(StockFailureCode.mismatchTotals);
        }
        issueSnaps[line.issueId] = issue;

        if (!stockSnaps.containsKey(line.bookId)) {
          final sSnap = await tx.get(_stockRef.doc(line.bookId));
          stockSnaps[line.bookId] = sSnap.exists
              ? StockItem.fromFirestore(sSnap)
              : StockItem(
                  bookId: line.bookId,
                  centreId: centreId,
                  total: 0,
                  issued: 0,
                  available: 0,
                );
        }
      }

      for (final line in lines) {
        final issue = issueSnaps[line.issueId];
        if (issue == null) continue;
        final stock = stockSnaps[line.bookId]!;

        final nextReturned = issue.qtyReturned + line.qtyReturned;
        final nextSold = issue.qtySold + line.qtySold;
        tx.update(_issuesRef.doc(line.issueId), {
          'qtyReturned': nextReturned,
          'qtySold': nextSold,
          'status': IssueStatus.closed.firestoreValue,
        });

        final nextTotal = (stock.total - line.qtySold).clamp(0, 1 << 30);
        final nextIssued =
            (stock.issued - line.qtyReturned - line.qtySold).clamp(0, nextTotal);
        final updatedStock = StockItem(
          bookId: line.bookId,
          centreId: centreId,
          total: nextTotal,
          issued: nextIssued,
          available: nextTotal - nextIssued,
          lowThreshold: stock.lowThreshold,
        );
        stockSnaps[line.bookId] = updatedStock;
        tx.set(_stockRef.doc(line.bookId), updatedStock.toMap());

        final movDoc = _movementsRef.doc();
        tx.set(
          movDoc,
          StockMovement(
            id: movDoc.id,
            centreId: centreId,
            bookId: line.bookId,
            type: StockMovementType.returnBook,
            qty: line.qtyReturned,
            devoteeId: devoteeId,
            byUid: byUid,
            note: 'Sold: ${line.qtySold}',
          ).toMap(includeServerTimestamp: true),
        );
      }
    });
    } on StockFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }
}

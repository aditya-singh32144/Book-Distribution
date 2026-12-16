import 'package:cloud_firestore/cloud_firestore.dart';

enum StockMovementType {
  receive('receive'),
  issue('issue'),
  returnBook('return'),
  adjust('adjust');

  const StockMovementType(this.firestoreValue);

  final String firestoreValue;

  static StockMovementType fromString(String? value) {
    return StockMovementType.values.firstWhere(
      (t) => t.firestoreValue == value,
      orElse: () => StockMovementType.adjust,
    );
  }
}

/// Stock audit trail item at `stockMovements/{id}`.
class StockMovement {
  const StockMovement({
    required this.id,
    required this.centreId,
    required this.bookId,
    required this.type,
    required this.qty,
    this.devoteeId,
    required this.byUid,
    required this.note,
    this.createdAt,
  });

  final String id;
  final String centreId;
  final String bookId;
  final StockMovementType type;
  final int qty;
  final String? devoteeId;
  final String byUid;
  final String note;
  final DateTime? createdAt;

  factory StockMovement.fromMap(String id, Map<String, dynamic> data) {
    final rawCreatedAt = data['createdAt'];
    return StockMovement(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      bookId: (data['bookId'] as String?) ?? '',
      type: StockMovementType.fromString(data['type'] as String?),
      qty: (data['qty'] as num?)?.toInt() ?? 0,
      devoteeId: data['devoteeId'] as String?,
      byUid: (data['byUid'] as String?) ?? '',
      note: (data['note'] as String?) ?? '',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  factory StockMovement.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return StockMovement.fromMap(
      doc.id,
      doc.data() ?? const <String, dynamic>{},
    );
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return <String, dynamic>{
      'centreId': centreId,
      'bookId': bookId,
      'type': type.firestoreValue,
      'qty': qty,
      'devoteeId': devoteeId,
      'byUid': byUid,
      'note': note,
      'createdAt': includeServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
    };
  }
}


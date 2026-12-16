import 'package:cloud_firestore/cloud_firestore.dart';

/// Stock level for a book at `stock/{bookId}`.
class StockItem {
  const StockItem({
    required this.bookId,
    required this.centreId,
    required this.total,
    required this.issued,
    required this.available,
    this.lowThreshold = 10,
  });

  final String bookId;
  final String centreId;
  final int total;
  final int issued;
  final int available;
  final int lowThreshold;

  bool get isLowStock => available <= lowThreshold;

  factory StockItem.fromMap(String bookId, Map<String, dynamic> data) {
    final total = (data['total'] as num?)?.toInt() ?? 0;
    final issued = (data['issued'] as num?)?.toInt() ?? 0;
    final available = (data['available'] as num?)?.toInt() ?? (total - issued);
    return StockItem(
      bookId: bookId,
      centreId: (data['centreId'] as String?) ?? '',
      total: total,
      issued: issued,
      available: available,
      lowThreshold: (data['lowThreshold'] as num?)?.toInt() ?? 10,
    );
  }

  factory StockItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return StockItem.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'centreId': centreId,
      'total': total,
      'issued': issued,
      'available': total - issued,
      'lowThreshold': lowThreshold,
    };
  }
}


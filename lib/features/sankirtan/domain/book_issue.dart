import 'package:cloud_firestore/cloud_firestore.dart';

enum IssueStatus {
  open('open'),
  closed('closed');

  const IssueStatus(this.firestoreValue);

  final String firestoreValue;

  static IssueStatus fromString(String? value) {
    return IssueStatus.values.firstWhere(
      (s) => s.firestoreValue == value,
      orElse: () => IssueStatus.open,
    );
  }
}

/// Book issue record at `issues/{id}`.
class BookIssue {
  const BookIssue({
    required this.id,
    required this.centreId,
    required this.devoteeId,
    required this.bookId,
    required this.qtyIssued,
    required this.qtyReturned,
    required this.qtySold,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String centreId;
  final String devoteeId;
  final String bookId;
  final int qtyIssued;
  final int qtyReturned;
  final int qtySold;
  final IssueStatus status;
  final DateTime? createdAt;

  int get qtyPending => (qtyIssued - qtyReturned - qtySold).clamp(0, qtyIssued);

  factory BookIssue.fromMap(String id, Map<String, dynamic> data) {
    final rawCreatedAt = data['createdAt'];
    return BookIssue(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      devoteeId: (data['devoteeId'] as String?) ?? '',
      bookId: (data['bookId'] as String?) ?? '',
      qtyIssued: (data['qtyIssued'] as num?)?.toInt() ?? 0,
      qtyReturned: (data['qtyReturned'] as num?)?.toInt() ?? 0,
      qtySold: (data['qtySold'] as num?)?.toInt() ?? 0,
      status: IssueStatus.fromString(data['status'] as String?),
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  factory BookIssue.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return BookIssue.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return <String, dynamic>{
      'centreId': centreId,
      'devoteeId': devoteeId,
      'bookId': bookId,
      'qtyIssued': qtyIssued,
      'qtyReturned': qtyReturned,
      'qtySold': qtySold,
      'status': status.firestoreValue,
      'createdAt': includeServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
    };
  }
}


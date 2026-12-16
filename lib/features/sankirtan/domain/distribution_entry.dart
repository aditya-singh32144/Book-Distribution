import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/book_counting.dart';

enum EntryStatus {
  valid('valid'),
  rejected('rejected');

  const EntryStatus(this.firestoreValue);

  final String firestoreValue;

  static EntryStatus fromString(String? value) {
    return EntryStatus.values.firstWhere(
      (s) => s.firestoreValue == value,
      orElse: () => EntryStatus.valid,
    );
  }
}

/// Distribution entry at `entries/{id}`.
class DistributionEntry {
  const DistributionEntry({
    required this.id,
    required this.centreId,
    required this.devoteeId,
    required this.devoteeName,
    required this.bookId,
    required this.category,
    required this.qty,
    required this.books,
    this.location,
    required this.dateKey,
    this.createdAt,
    this.editedByAdmin = false,
    this.status = EntryStatus.valid,
    this.rejectReason,
  });

  final String id;
  final String centreId;
  final String devoteeId;
  final String devoteeName;
  final String bookId;
  final BookCategory category;
  final int qty;
  final int books;
  final String? location;
  final String dateKey;
  final DateTime? createdAt;
  final bool editedByAdmin;
  final EntryStatus status;
  final String? rejectReason;

  factory DistributionEntry.fromMap(String id, Map<String, dynamic> data) {
    final rawCreatedAt = data['createdAt'];
    return DistributionEntry(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      devoteeId: (data['devoteeId'] as String?) ?? '',
      devoteeName: (data['devoteeName'] as String?) ?? '',
      bookId: (data['bookId'] as String?) ?? '',
      category: BookCategory.values.firstWhere(
        (c) => c.name == data['category'],
        orElse: () => BookCategory.small,
      ),
      qty: (data['qty'] as num?)?.toInt() ?? 0,
      books: (data['books'] as num?)?.toInt() ?? 0,
      location: data['location'] as String?,
      dateKey: (data['dateKey'] as String?) ?? '',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
      editedByAdmin: data['editedByAdmin'] as bool? ?? false,
      status: EntryStatus.fromString(data['status'] as String?),
      rejectReason: data['rejectReason'] as String?,
    );
  }

  factory DistributionEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return DistributionEntry.fromMap(
      doc.id,
      doc.data() ?? const <String, dynamic>{},
    );
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return <String, dynamic>{
      'centreId': centreId,
      'devoteeId': devoteeId,
      'devoteeName': devoteeName,
      'bookId': bookId,
      'category': category.name,
      'qty': qty,
      'books': books,
      'location': location,
      'dateKey': dateKey,
      'createdAt': includeServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
      'editedByAdmin': editedByAdmin,
      'status': status.firestoreValue,
      'rejectReason': rejectReason,
    };
  }

  DistributionEntry copyWith({
    String? devoteeName,
    String? bookId,
    BookCategory? category,
    int? qty,
    int? books,
    String? location,
    String? dateKey,
    bool? editedByAdmin,
    EntryStatus? status,
    String? rejectReason,
  }) {
    return DistributionEntry(
      id: id,
      centreId: centreId,
      devoteeId: devoteeId,
      devoteeName: devoteeName ?? this.devoteeName,
      bookId: bookId ?? this.bookId,
      category: category ?? this.category,
      qty: qty ?? this.qty,
      books: books ?? this.books,
      location: location ?? this.location,
      dateKey: dateKey ?? this.dateKey,
      createdAt: createdAt,
      editedByAdmin: editedByAdmin ?? this.editedByAdmin,
      status: status ?? this.status,
      rejectReason: rejectReason ?? this.rejectReason,
    );
  }
}


import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/book_counting.dart';

/// Daily aggregated book counts at `dailyStats/{dateKey_devoteeId}`.
/// All counters are in weighted books (e.g. SB full set = 18 books).
class DailyStat {
  const DailyStat({
    required this.id,
    required this.centreId,
    required this.devoteeId,
    required this.devoteeName,
    required this.dateKey,
    this.books = 0,
    this.sb = 0,
    this.kb = 0,
    this.bg = 0,
    this.maha = 0,
    this.big = 0,
    this.medium = 0,
    this.small = 0,
  });

  final String id;
  final String centreId;
  final String devoteeId;
  final String devoteeName;
  final String dateKey;
  final int books;
  final int sb;
  final int kb;
  final int bg;
  final int maha;
  final int big;
  final int medium;
  final int small;

  static String docId(String dateKey, String devoteeId) =>
      '${dateKey}_$devoteeId';

  factory DailyStat.fromMap(String id, Map<String, dynamic> data) {
    return DailyStat(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      devoteeId: (data['devoteeId'] as String?) ?? '',
      devoteeName: (data['devoteeName'] as String?) ?? '',
      dateKey: (data['dateKey'] as String?) ?? '',
      books: (data['books'] as num?)?.toInt() ?? 0,
      sb: (data['sb'] as num?)?.toInt() ?? 0,
      kb: (data['kb'] as num?)?.toInt() ?? 0,
      bg: (data['bg'] as num?)?.toInt() ?? 0,
      maha: (data['maha'] as num?)?.toInt() ?? 0,
      big: (data['big'] as num?)?.toInt() ?? 0,
      medium: (data['medium'] as num?)?.toInt() ?? 0,
      small: (data['small'] as num?)?.toInt() ?? 0,
    );
  }

  factory DailyStat.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return DailyStat.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'centreId': centreId,
      'devoteeId': devoteeId,
      'devoteeName': devoteeName,
      'dateKey': dateKey,
      'books': books,
      'sb': sb,
      'kb': kb,
      'bg': bg,
      'maha': maha,
      'big': big,
      'medium': medium,
      'small': small,
    };
  }
}

/// Computes the signed delta for `dailyStats` counters when adding (`sign = 1`)
/// or reversing (`sign = -1`) an entry.
class DailyStatDelta {
  const DailyStatDelta({
    required this.books,
    required this.sb,
    required this.kb,
    required this.bg,
    required this.maha,
    required this.big,
    required this.medium,
    required this.small,
  });

  final int books;
  final int sb;
  final int kb;
  final int bg;
  final int maha;
  final int big;
  final int medium;
  final int small;

  factory DailyStatDelta.forEntry({
    required BookCategory category,
    required int books,
    String? bookCode,
    int sign = 1,
  }) {
    final signedBooks = books * sign;
    final isSb = category == BookCategory.mahaBig ||
        bookCode == 'sb_canto1' ||
        bookCode == 'sb_set';
    final isBg = bookCode == 'bg';
    final isKb = bookCode == 'kb';

    return DailyStatDelta(
      books: signedBooks,
      sb: isSb ? signedBooks : 0,
      kb: isKb ? signedBooks : 0,
      bg: isBg ? signedBooks : 0,
      maha: category == BookCategory.mahaBig ? signedBooks : 0,
      big: category == BookCategory.big ? signedBooks : 0,
      medium: category == BookCategory.medium ? signedBooks : 0,
      small: category == BookCategory.small ? signedBooks : 0,
    );
  }

  Map<String, dynamic> toFirestoreIncrement({
    required String centreId,
    required String devoteeId,
    required String devoteeName,
    required String dateKey,
  }) {
    return <String, dynamic>{
      'centreId': centreId,
      'devoteeId': devoteeId,
      'devoteeName': devoteeName,
      'dateKey': dateKey,
      'books': FieldValue.increment(books),
      'sb': FieldValue.increment(sb),
      'kb': FieldValue.increment(kb),
      'bg': FieldValue.increment(bg),
      'maha': FieldValue.increment(maha),
      'big': FieldValue.increment(big),
      'medium': FieldValue.increment(medium),
      'small': FieldValue.increment(small),
    };
  }
}


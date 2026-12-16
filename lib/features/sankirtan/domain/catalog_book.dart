import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/book_counting.dart';

enum CatalogLanguage {
  en('en'),
  hi('hi'),
  none('none');

  const CatalogLanguage(this.firestoreValue);

  final String firestoreValue;

  static CatalogLanguage fromString(String? value) {
    return CatalogLanguage.values.firstWhere(
      (lang) => lang.firestoreValue == value,
      orElse: () => CatalogLanguage.none,
    );
  }
}

/// Book entry in `catalog/{bookId}`.
class CatalogBook {
  const CatalogBook({
    required this.id,
    required this.centreId,
    required this.category,
    this.titleEn,
    this.titleHi,
    required this.language,
    required this.booksPerUnit,
    this.code,
    required this.sortOrder,
    required this.active,
  });

  final String id;
  final String centreId;
  final BookCategory category;
  final String? titleEn;
  final String? titleHi;
  final CatalogLanguage language;
  final int booksPerUnit;
  final String? code;
  final int sortOrder;
  final bool active;

  /// Display name is `titleEn` when language is `en` and `titleHi` when `hi`.
  String get displayName {
    return switch (language) {
      CatalogLanguage.en => titleEn ?? titleHi ?? '',
      CatalogLanguage.hi => titleHi ?? titleEn ?? '',
      CatalogLanguage.none => titleEn ?? titleHi ?? '',
    };
  }

  /// Localized display name when a bilingual item (like Maha Big / Big) is
  /// rendered under a specific UI locale.
  String displayNameForLocale(String languageCode) {
    if (language == CatalogLanguage.en) return titleEn ?? titleHi ?? '';
    if (language == CatalogLanguage.hi) return titleHi ?? titleEn ?? '';
    if (languageCode == 'hi') return titleHi ?? titleEn ?? '';
    return titleEn ?? titleHi ?? '';
  }

  factory CatalogBook.fromMap(String id, Map<String, dynamic> data) {
    return CatalogBook(
      id: id,
      centreId: (data['centreId'] as String?) ?? '',
      category: _categoryFromString(data['category'] as String?),
      titleEn: data['titleEn'] as String?,
      titleHi: data['titleHi'] as String?,
      language: CatalogLanguage.fromString(data['language'] as String?),
      booksPerUnit: (data['booksPerUnit'] as num?)?.toInt() ?? 1,
      code: data['code'] as String?,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      active: data['active'] as bool? ?? true,
    );
  }

  factory CatalogBook.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return CatalogBook.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'centreId': centreId,
      'category': category.name,
      'titleEn': titleEn,
      'titleHi': titleHi,
      'language': language.firestoreValue,
      'booksPerUnit': booksPerUnit,
      'code': code,
      'sortOrder': sortOrder,
      'active': active,
    };
  }

  static BookCategory _categoryFromString(String? value) {
    return BookCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => BookCategory.small,
    );
  }
}

/// Computes total weighted books for [qty] units of [book].
int booksFor(CatalogBook book, int qty) {
  if (qty <= 0) return 0;
  return qty * book.booksPerUnit;
}


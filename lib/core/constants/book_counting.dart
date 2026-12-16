/// Book categories and counting weights used everywhere in the app.
enum BookCategory {
  mahaBig,
  big,
  medium,
  small,
}

/// Maha Big Book = Srimad Bhagavatam.
/// - [firstCantoOnly] counts as 1 book.
/// - [fullSet] counts as 18 books.
enum MahaBigVariant {
  firstCantoOnly(weight: 1),
  fullSet(weight: 18);

  const MahaBigVariant({required this.weight});

  final int weight;
}

/// Big Book = Bhagavad-gita As It Is (Bg) and Krishna Book (Kb), 1 each.
enum BigBookTitle {
  bhagavadGitaAsItIs(code: 'Bg', weight: 1),
  krishnaBook(code: 'Kb', weight: 1);

  const BigBookTitle({required this.code, required this.weight});

  final String code;
  final int weight;
}

enum BookLanguage {
  english,
  hindi,
}

/// Expected catalog counts (full catalog titles added in Prompt 3).
abstract final class BookCatalogCounts {
  static const int mediumEnglishCount = 19;
  static const int mediumHindiCount = 19;
  static const int smallEnglishCount = 24;
  static const int smallHindiCount = 20;
}

/// Computes weighted book totals according to the sankirtan counting rules.
int calculateWeightedBookCount({
  required BookCategory category,
  required int quantity,
  MahaBigVariant? mahaBigVariant,
}) {
  if (quantity <= 0) return 0;

  return switch (category) {
    BookCategory.mahaBig =>
      quantity * (mahaBigVariant ?? MahaBigVariant.firstCantoOnly).weight,
    BookCategory.big => quantity,
    BookCategory.medium => quantity,
    BookCategory.small => quantity,
  };
}


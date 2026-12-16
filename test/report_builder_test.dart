import 'package:book_distribution/core/constants/book_counting.dart';
import 'package:book_distribution/features/reports/domain/report_builder.dart';
import 'package:book_distribution/features/sankirtan/data/catalog_seed.dart';
import 'package:book_distribution/features/sankirtan/domain/distribution_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = CatalogSeed.buildForCentre('c1');
  final catalogById = {for (final b in catalog) b.id: b};

  // Reference time: 2026-12-15 18:00 IST -> yesterday is 2026-12-14
  final refNow = DateTime.utc(2026, 12, 15, 12, 30);
  final yesterdayIst = DateTime.utc(2026, 12, 14, 10, 0);

  final sampleEntries = [
    // Devotee A: 1 Full Set (18 SB) + 1 Bg
    const DistributionEntry(
      id: 'e1',
      centreId: 'c1',
      devoteeId: 'd1',
      devoteeName: 'Devotee Alpha',
      bookId: 'c1_sb_set',
      category: BookCategory.mahaBig,
      qty: 1,
      books: 18,
      dateKey: '2026-12-14',
      status: EntryStatus.valid,
    ),
    const DistributionEntry(
      id: 'e2',
      centreId: 'c1',
      devoteeId: 'd1',
      devoteeName: 'Devotee Alpha',
      bookId: 'c1_bg',
      category: BookCategory.big,
      qty: 1,
      books: 1,
      dateKey: '2026-12-14',
      status: EntryStatus.valid,
    ),
    // Devotee B: 2 KB + 1 BG = 3
    const DistributionEntry(
      id: 'e3',
      centreId: 'c1',
      devoteeId: 'd2',
      devoteeName: 'Devotee Beta',
      bookId: 'c1_kb',
      category: BookCategory.big,
      qty: 2,
      books: 2,
      dateKey: '2026-12-14',
      status: EntryStatus.valid,
    ),
    const DistributionEntry(
      id: 'e4',
      centreId: 'c1',
      devoteeId: 'd2',
      devoteeName: 'Devotee Beta',
      bookId: 'c1_bg',
      category: BookCategory.big,
      qty: 1,
      books: 1,
      dateKey: '2026-12-14',
      status: EntryStatus.valid,
    ),
    // Devotee C: Medium (2) + Small (5) only -> counts in Active Devotees (3),
    // omitted from Message 2 numbered SB/KB/BG list
    const DistributionEntry(
      id: 'e5',
      centreId: 'c1',
      devoteeId: 'd3',
      devoteeName: 'Devotee Gamma',
      bookId: 'c1_med_en_01',
      category: BookCategory.medium,
      qty: 2,
      books: 2,
      dateKey: '2026-12-14',
      status: EntryStatus.valid,
    ),
    const DistributionEntry(
      id: 'e6',
      centreId: 'c1',
      devoteeId: 'd3',
      devoteeName: 'Devotee Gamma',
      bookId: 'c1_sml_en_01',
      category: BookCategory.small,
      qty: 5,
      books: 5,
      dateKey: '2026-12-14',
      status: EntryStatus.valid,
    ),
    // Rejected entry must be excluded from both reports
    const DistributionEntry(
      id: 'e7',
      centreId: 'c1',
      devoteeId: 'd2',
      devoteeName: 'Devotee Beta',
      bookId: 'c1_bg',
      category: BookCategory.big,
      qty: 10,
      books: 10,
      dateKey: '2026-12-14',
      status: EntryStatus.rejected,
      rejectReason: 'Duplicate',
    ),
  ];

  test('Message 1 matches exact Daily Category Report format and padding', () {
    final msg = ReportBuilder.buildDailyCategoryReport(
      entries: sampleEntries,
      date: yesterdayIst,
      referenceNow: refNow,
    );

    const expected = 'Hare Krishna 🙏\n'
        '\n'
        'For the transcendental pleasure of Sri Sri Radha Raman Bihari ji, Sri Sri Gaur Nitai, Guru Parampara and His Divine Grace A.C. Bhaktivedanta Swami Srila Prabhupāda and the assembled Vaishnavas. We are pleased to present yesterday\'s Transcendental Book Distribution Report.\n'
        '\n'
        'Category                       Quantity\n'
        '\n'
        '📚 Maha Big Book.       18\n'
        '📖 Big Book.(Bg, Kb).   4\n'
        '📘 Medium Book.         02\n'
        '📕 Small Book.              5\n'
        '\n'
        'Total Books-                   29\n'
        '\n'
        '"Books are the Bṛhat Mṛdaṅga."\n'
        '— His Divine Grace A.C. Bhaktivedanta Swami Śrīla Prabhupāda';

    expect(msg, expected);
  });

  test('Message 2 matches exact Devotee-wise Report format and rules', () {
    final msg = ReportBuilder.buildDevoteeWiseReport(
      entries: sampleEntries,
      catalogById: catalogById,
      date: yesterdayIst,
      adminName: 'Centre Admin',
    );

    const expected = 'Active Devotees: 3\n'
        '\n'
        '1. Devotee Alpha — SB 18, KB 0, BG 1 = 19\n'
        '2. Devotee Beta — SB 0, KB 2, BG 1 = 3\n'
        '\n'
        'Total: SB 18 | KB 2 | BG 2 = 22\n'
        '\n'
        'Your servant,\n'
        'Centre Admin';

    expect(msg, expected);
  });

  test('MonthlySummary and CSV export exclude rejected entries', () {
    final summary = ReportBuilder.buildMonthlySummary(
      entries: sampleEntries,
      monthDate: yesterdayIst,
    );
    expect(summary.maha, 18);
    expect(summary.big, 4);
    expect(summary.medium, 2);
    expect(summary.small, 5);
    expect(summary.total, 29);

    final csv = ReportBuilder.buildCsvExport(
      entries: sampleEntries,
      catalogById: catalogById,
      startKey: '2026-12-01',
      endKey: '2026-12-31',
    );
    expect(csv.contains('Devotee Alpha'), isTrue);
    expect(csv.contains('Duplicate'), isFalse);
  });
}


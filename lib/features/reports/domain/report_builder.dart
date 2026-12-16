import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/book_counting.dart';
import '../../sankirtan/domain/catalog_book.dart';
import '../../sankirtan/domain/distribution_entry.dart';

class MonthlySummary {
  const MonthlySummary({
    required this.maha,
    required this.big,
    required this.medium,
    required this.small,
    required this.total,
    required this.byDevotee,
  });

  final int maha;
  final int big;
  final int medium;
  final int small;
  final int total;
  final List<({String name, int books})> byDevotee;
}

class _DevoteeBigTotals {
  _DevoteeBigTotals(this.name);

  final String name;
  int sb = 0;
  int kb = 0;
  int bg = 0;

  int get sum => sb + kb + bg;
}

abstract final class ReportBuilder {
  /// Resolves `{day}` for Message 1 using Asia/Kolkata time.
  static String formatDayLabel(
    DateTime targetIstDate, {
    DateTime? referenceNow,
  }) {
    if (IstDateHelper.isYesterday(targetIstDate, referenceNow: referenceNow)) {
      return "yesterday's";
    }
    if (IstDateHelper.isToday(targetIstDate, referenceNow: referenceNow)) {
      return "today's";
    }
    return "${DateFormat('dd MMM yyyy').format(IstDateHelper.toIst(targetIstDate))}'s";
  }

  /// MESSAGE 1: DAILY CATEGORY REPORT.
  /// Excludes rejected entries. Medium is zero-padded to 2 digits.
  static String buildDailyCategoryReport({
    required List<DistributionEntry> entries,
    required DateTime date,
    DateTime? referenceNow,
  }) {
    final targetKey = IstDateHelper.dateKey(date);
    var maha = 0;
    var big = 0;
    var medium = 0;
    var small = 0;

    for (final e in entries) {
      if (e.status != EntryStatus.valid || e.dateKey != targetKey) continue;
      switch (e.category) {
        case BookCategory.mahaBig:
          maha += e.books;
        case BookCategory.big:
          big += e.books;
        case BookCategory.medium:
          medium += e.books;
        case BookCategory.small:
          small += e.books;
      }
    }

    final total = maha + big + medium + small;
    final day = formatDayLabel(date, referenceNow: referenceNow);
    final mediumStr = medium.toString().padLeft(2, '0');

    return 'Hare Krishna 🙏\n'
        '\n'
        'For the transcendental pleasure of Sri Sri Radha Raman Bihari ji, Sri Sri Gaur Nitai, Guru Parampara and His Divine Grace A.C. Bhaktivedanta Swami Srila Prabhupāda and the assembled Vaishnavas. We are pleased to present $day Transcendental Book Distribution Report.\n'
        '\n'
        'Category                       Quantity\n'
        '\n'
        '📚 Maha Big Book.       $maha\n'
        '📖 Big Book.(Bg, Kb).   $big\n'
        '📘 Medium Book.         $mediumStr\n'
        '📕 Small Book.              $small\n'
        '\n'
        'Total Books-                   $total\n'
        '\n'
        '"Books are the Bṛhat Mṛdaṅga."\n'
        '— His Divine Grace A.C. Bhaktivedanta Swami Śrīla Prabhupāda';
  }

  /// MESSAGE 2: DEVOTEE-WISE MESSAGE (plain: no greeting, no quote).
  /// `adminName` comes strictly from the logged-in admin's profile.
  static String buildDevoteeWiseReport({
    required List<DistributionEntry> entries,
    required Map<String, CatalogBook> catalogById,
    required DateTime date,
    required String adminName,
  }) {
    final targetKey = IstDateHelper.dateKey(date);
    final activeDevoteeIds = <String>{};
    final byDevotee = <String, _DevoteeBigTotals>{};

    for (final e in entries) {
      if (e.status != EntryStatus.valid || e.dateKey != targetKey) continue;
      activeDevoteeIds.add(e.devoteeId);

      final book = catalogById[e.bookId];
      final code = book?.code;
      final isSb = e.category == BookCategory.mahaBig ||
          code == 'sb_canto1' ||
          code == 'sb_set';
      final isKb = code == 'kb';
      final isBg = code == 'bg';

      if (!isSb && !isKb && !isBg) continue;

      final acc = byDevotee.putIfAbsent(
        e.devoteeId,
        () => _DevoteeBigTotals(e.devoteeName),
      );
      if (isSb) acc.sb += e.books;
      if (isKb) acc.kb += e.books;
      if (isBg) acc.bg += e.books;
    }

    final ranked = byDevotee.values.where((d) => d.sum > 0).toList()
      ..sort((a, b) {
        final cmp = b.sum.compareTo(a.sum);
        if (cmp != 0) return cmp;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    var sbTotal = 0;
    var kbTotal = 0;
    var bgTotal = 0;
    final lines = <String>[];

    for (var i = 0; i < ranked.length; i++) {
      final d = ranked[i];
      sbTotal += d.sb;
      kbTotal += d.kb;
      bgTotal += d.bg;
      lines.add(
        '${i + 1}. ${d.name} — SB ${d.sb}, KB ${d.kb}, BG ${d.bg} = ${d.sum}',
      );
    }

    final allTotal = sbTotal + kbTotal + bgTotal;
    final buffer = StringBuffer()
      ..writeln('Active Devotees: ${activeDevoteeIds.length}')
      ..writeln();

    for (final line in lines) {
      buffer.writeln(line);
    }
    if (lines.isNotEmpty) {
      buffer.writeln();
    }

    buffer
      ..writeln(
        'Total: SB $sbTotal | KB $kbTotal | BG $bgTotal = $allTotal',
      )
      ..writeln()
      ..writeln('Your servant,')
      ..write(adminName);

    return buffer.toString();
  }

  /// Monthly summary (IST month `yyyy-MM`) by category and by devotee.
  static MonthlySummary buildMonthlySummary({
    required List<DistributionEntry> entries,
    required DateTime monthDate,
  }) {
    final monthPrefix = DateFormat('yyyy-MM').format(IstDateHelper.toIst(monthDate));
    var maha = 0;
    var big = 0;
    var medium = 0;
    var small = 0;
    final devoteeTotals = <String, ({String name, int books})>{};

    for (final e in entries) {
      if (e.status != EntryStatus.valid || !e.dateKey.startsWith(monthPrefix)) {
        continue;
      }
      switch (e.category) {
        case BookCategory.mahaBig:
          maha += e.books;
        case BookCategory.big:
          big += e.books;
        case BookCategory.medium:
          medium += e.books;
        case BookCategory.small:
          small += e.books;
      }
      final prev = devoteeTotals[e.devoteeId];
      devoteeTotals[e.devoteeId] = (
        name: e.devoteeName,
        books: (prev?.books ?? 0) + e.books,
      );
    }

    final sortedDevotees = devoteeTotals.values.toList()
      ..sort((a, b) {
        final cmp = b.books.compareTo(a.books);
        if (cmp != 0) return cmp;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return MonthlySummary(
      maha: maha,
      big: big,
      medium: medium,
      small: small,
      total: maha + big + medium + small,
      byDevotee: sortedDevotees,
    );
  }

  /// Builds a CSV export for valid entries within `[startKey, endKey]`.
  static String buildCsvExport({
    required List<DistributionEntry> entries,
    required Map<String, CatalogBook> catalogById,
    required String startKey,
    required String endKey,
  }) {
    final buffer = StringBuffer()
      ..writeln('dateKey,devoteeName,category,bookTitle,qty,books,location');

    final filtered = entries.where((e) {
      if (e.status != EntryStatus.valid) return false;
      return e.dateKey.compareTo(startKey) >= 0 &&
          e.dateKey.compareTo(endKey) <= 0;
    }).toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));

    String csvEscape(String? value) {
      final v = (value ?? '').replaceAll('"', '""');
      return '"$v"';
    }

    for (final e in filtered) {
      final title = catalogById[e.bookId]?.displayName ?? e.bookId;
      buffer.writeln(
        '${csvEscape(e.dateKey)},'
        '${csvEscape(e.devoteeName)},'
        '${csvEscape(e.category.name)},'
        '${csvEscape(title)},'
        '${e.qty},'
        '${e.books},'
        '${csvEscape(e.location)}',
      );
    }

    return buffer.toString();
  }
}


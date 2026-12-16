import 'package:intl/intl.dart';

/// Date and time helpers locked to Asia/Kolkata (IST = UTC+05:30).
/// India Standard Time has no daylight saving time, so a fixed offset of
/// +05:30 from UTC is exact and works offline without timezone asset loading.
abstract final class IstTime {
  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  /// Current wall-clock time in Asia/Kolkata represented as a UTC-backed
  /// [DateTime] whose year/month/day/hour/minute/second match IST.
  static DateTime nowIst() => toIst(DateTime.now());

  /// Converts any [DateTime] to Asia/Kolkata wall-clock components.
  static DateTime toIst(DateTime dateTime) {
    final utc = dateTime.isUtc ? dateTime : dateTime.toUtc();
    return utc.add(istOffset);
  }

  /// Returns midnight (00:00:00) in Asia/Kolkata for the given instant.
  static DateTime startOfDayIst(DateTime dateTime) {
    final ist = toIst(dateTime);
    return DateTime.utc(ist.year, ist.month, ist.day);
  }

  /// Canonical YYYY-MM-DD key in Asia/Kolkata time.
  static String dateKey(DateTime dateTime) {
    final ist = toIst(dateTime);
    return DateFormat('yyyy-MM-dd').format(ist);
  }

  static bool isSameIstDay(DateTime a, DateTime b) {
    final istA = toIst(a);
    final istB = toIst(b);
    return istA.year == istB.year &&
        istA.month == istB.month &&
        istA.day == istB.day;
  }

  static bool isTodayIst(DateTime dateTime, {DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    return isSameIstDay(dateTime, now);
  }

  static bool isYesterdayIst(DateTime dateTime, {DateTime? referenceNow}) {
    final nowIst = toIst(referenceNow ?? DateTime.now());
    final yesterdayIst = nowIst.subtract(const Duration(days: 1));
    final targetIst = toIst(dateTime);
    return targetIst.year == yesterdayIst.year &&
        targetIst.month == yesterdayIst.month &&
        targetIst.day == yesterdayIst.day;
  }
}


import 'package:intl/intl.dart';

/// Single place to rename the application.
abstract final class AppConstants {
  static const String appName = 'Book Distribution';
}

/// Asia/Kolkata (IST = UTC+05:30) date helpers.
/// India Standard Time has no daylight saving time, so a fixed +05:30 offset
/// from UTC is exact and works offline.
abstract final class IstDateHelper {
  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  static DateTime nowIst() => toIst(DateTime.now());

  static DateTime toIst(DateTime dateTime) {
    final utc = dateTime.isUtc ? dateTime : dateTime.toUtc();
    return utc.add(istOffset);
  }

  /// Returns the IST date key formatted as `yyyy-MM-dd`.
  static String dateKey(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd').format(toIst(dateTime));
  }

  static bool isToday(DateTime dateTime, {DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    return dateKey(dateTime) == dateKey(now);
  }

  static bool isYesterday(DateTime dateTime, {DateTime? referenceNow}) {
    final yesterdayIst =
        toIst(referenceNow ?? DateTime.now()).subtract(const Duration(days: 1));
    final targetIst = toIst(dateTime);
    return targetIst.year == yesterdayIst.year &&
        targetIst.month == yesterdayIst.month &&
        targetIst.day == yesterdayIst.day;
  }
}


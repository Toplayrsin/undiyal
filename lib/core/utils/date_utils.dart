import 'package:intl/intl.dart';

enum LoanFrequency {
  daily,
  weekly,
  monthly,
  yearly,
  customDays,
}

extension LoanFrequencyExtension on LoanFrequency {
  String get key {
    switch (this) {
      case LoanFrequency.daily:
        return 'daily';
      case LoanFrequency.weekly:
        return 'weekly';
      case LoanFrequency.monthly:
        return 'monthly';
      case LoanFrequency.yearly:
        return 'yearly';
      case LoanFrequency.customDays:
        return 'custom_days';
    }
  }

  static LoanFrequency fromString(String val) {
    switch (val) {
      case 'daily':
        return LoanFrequency.daily;
      case 'weekly':
        return LoanFrequency.weekly;
      case 'yearly':
        return LoanFrequency.yearly;
      case 'custom_days':
        return LoanFrequency.customDays;
      case 'monthly':
      default:
        return LoanFrequency.monthly;
    }
  }
}

class AppDateUtils {
  AppDateUtils._();

  /// Returns today's date formatted as YYYY-MM-DD
  static String getTodayDateString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// Parses YYYY-MM-DD safely into a local DateTime without UTC drift
  static DateTime parseDateString(String dateStr) {
    final parts = dateStr.split('-');
    if (parts.length == 3) {
      final year = int.tryParse(parts[0]) ?? 2026;
      final month = int.tryParse(parts[1]) ?? 1;
      final day = int.tryParse(parts[2]) ?? 1;
      return DateTime(year, month, day);
    }
    return DateTime.tryParse(dateStr) ?? DateTime.now();
  }

  /// Formats a DateTime to YYYY-MM-DD
  static String formatDateToString(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Friendly human format (e.g., "16 Nov 2026")
  static String formatDisplayDate(String dateStr) {
    final dt = parseDateString(dateStr);
    return DateFormat('dd MMM yyyy').format(dt);
  }

  /// Computes the next scheduled payment date based on frequency
  static String computeNextPayDate(
    String anchorDateStr,
    LoanFrequency frequency, {
    int customIntervalDays = 30,
  }) {
    final anchor = parseDateString(anchorDateStr);
    DateTime next;

    switch (frequency) {
      case LoanFrequency.daily:
        next = anchor.add(const Duration(days: 1));
        break;
      case LoanFrequency.weekly:
        next = anchor.add(const Duration(days: 7));
        break;
      case LoanFrequency.monthly:
        var year = anchor.year;
        var month = anchor.month + 1;
        if (month > 12) {
          year++;
          month = 1;
        }
        final maxDaysInMonth = DateTime(year, month + 1, 0).day;
        final day = anchor.day > maxDaysInMonth ? maxDaysInMonth : anchor.day;
        next = DateTime(year, month, day);
        break;
      case LoanFrequency.yearly:
        next = DateTime(anchor.year + 1, anchor.month, anchor.day);
        break;
      case LoanFrequency.customDays:
        final interval = customIntervalDays > 0 ? customIntervalDays : 30;
        next = anchor.add(Duration(days: interval));
        break;
    }

    return formatDateToString(next);
  }

  /// Returns difference in calendar days:
  /// > 0: future days away
  /// == 0: due today
  /// < 0: overdue
  static int getDaysRemaining(String targetDateStr) {
    final today = parseDateString(getTodayDateString());
    final target = parseDateString(targetDateStr);
    return target.difference(today).inDays;
  }
}

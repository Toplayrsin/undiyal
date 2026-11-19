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

class LoanReminderBadgeInfo {
  final String label;
  final bool isUrgent;
  final bool isOverdue;
  final int daysRemaining;

  const LoanReminderBadgeInfo({
    required this.label,
    required this.isUrgent,
    required this.isOverdue,
    required this.daysRemaining,
  });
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

  /// Minimalist friendly date label: e.g. "Today", "Tomorrow", "Yesterday", "14 Nov"
  static String formatFriendlyDate(String dateStr) {
    final days = getDaysRemaining(dateStr);
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days == -1) return 'Yesterday';

    final dt = parseDateString(dateStr);
    return DateFormat('d MMM').format(dt);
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

  /// Generates badge info for loan reminders
  static LoanReminderBadgeInfo getLoanReminderBadge(String nextPayDateStr) {
    final days = getDaysRemaining(nextPayDateStr);

    if (days < 0) {
      final overdueDays = days.abs();
      return LoanReminderBadgeInfo(
        label: overdueDays == 1 ? 'Overdue by 1 day' : 'Overdue by $overdueDays days',
        isUrgent: true,
        isOverdue: true,
        daysRemaining: days,
      );
    }

    if (days == 0) {
      return const LoanReminderBadgeInfo(
        label: 'Due Today',
        isUrgent: true,
        isOverdue: false,
        daysRemaining: 0,
      );
    }

    if (days == 1) {
      return const LoanReminderBadgeInfo(
        label: 'Due Tomorrow',
        isUrgent: true,
        isOverdue: false,
        daysRemaining: 1,
      );
    }

    if (days <= 5) {
      return LoanReminderBadgeInfo(
        label: 'Due in $days days',
        isUrgent: true,
        isOverdue: false,
        daysRemaining: days,
      );
    }

    return LoanReminderBadgeInfo(
      label: 'Due in $days days',
      isUrgent: false,
      isOverdue: false,
      daysRemaining: days,
    );
  }

  /// Calculates remaining installments count for a loan
  static int calculateRemainingInstallments(
    double totalAmount,
    double paidAmount,
    double? installmentAmount,
  ) {
    final remainingDebt = (totalAmount - paidAmount) > 0 ? (totalAmount - paidAmount) : 0.0;
    if (remainingDebt <= 0) return 0;
    if (installmentAmount == null || installmentAmount <= 0) return 1;
    return (remainingDebt / installmentAmount).ceil();
  }

  /// Estimates the completion date of a loan
  static String estimateCompletionDate(
    String nextPayDateStr,
    LoanFrequency frequency,
    int remainingInstallments, {
    int customIntervalDays = 30,
  }) {
    if (remainingInstallments <= 0) return 'Settled';
    if (remainingInstallments == 1) return nextPayDateStr;

    var current = nextPayDateStr;
    for (int i = 1; i < remainingInstallments; i++) {
      current = computeNextPayDate(current, frequency, customIntervalDays: customIntervalDays);
    }
    return current;
  }

  /// Formats month and year: e.g. "Mar 2027" or "Settled"
  static String formatMonthYear(String dateStr) {
    if (dateStr == 'Settled') return 'Settled';
    final dt = parseDateString(dateStr);
    return DateFormat('MMM yyyy').format(dt);
  }
}

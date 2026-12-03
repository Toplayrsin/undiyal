import '../../core/utils/date_utils.dart';

class LivingNeedItem {
  final String id;
  final String title;
  final double amount;
  final int cycleDays;
  final String? lastPaidDate; // YYYY-MM-DD (optional)

  const LivingNeedItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.cycleDays,
    this.lastPaidDate,
  });

  /// Daily set-aside needed: e.g., ₹900 / 40 days = ₹22.50/day
  double get dailyReserve => cycleDays > 0 ? amount / cycleDays : 0.0;

  /// Normalized 30-day reserve: e.g., (₹900 / 40) * 30 = ₹675/month
  double get monthlyReserve => dailyReserve * 30.0;

  /// Next refill / due date if lastPaidDate is set
  String? get nextDueDate {
    if (lastPaidDate == null || lastPaidDate!.isEmpty) return null;
    return AppDateUtils.computeNextPayDate(
      lastPaidDate!,
      LoanFrequency.customDays,
      customIntervalDays: cycleDays,
    );
  }

  /// Days remaining until next refill / empty
  int? get daysRemaining {
    final next = nextDueDate;
    if (next == null) return null;
    return AppDateUtils.getDaysRemaining(next);
  }

  LivingNeedItem copyWith({
    String? id,
    String? title,
    double? amount,
    int? cycleDays,
    String? lastPaidDate,
  }) {
    return LivingNeedItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      cycleDays: cycleDays ?? this.cycleDays,
      lastPaidDate: lastPaidDate ?? this.lastPaidDate,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'cycleDays': cycleDays,
        'lastPaidDate': lastPaidDate,
      };

  factory LivingNeedItem.fromMap(Map<String, dynamic> map) => LivingNeedItem(
        id: map['id'] as String,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        cycleDays: (map['cycleDays'] as num?)?.toInt() ?? 30,
        lastPaidDate: map['lastPaidDate'] as String?,
      );
}

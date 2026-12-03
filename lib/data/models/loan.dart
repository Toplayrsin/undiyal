import '../../core/utils/date_utils.dart';

enum LoanType {
  borrowed, // Debts I owe
  lent, // Money lent out to others
}

class LoanPaymentRecord {
  final String id;
  final String loanId;
  final double amount;
  final String date; // YYYY-MM-DD
  final String? note;
  final String paymentType; // 'principal' | 'interest'

  const LoanPaymentRecord({
    required this.id,
    required this.loanId,
    required this.amount,
    required this.date,
    this.note,
    this.paymentType = 'principal',
  });

  bool get isInterest => paymentType == 'interest';

  Map<String, dynamic> toMap() => {
        'id': id,
        'loanId': loanId,
        'amount': amount,
        'date': date,
        'note': note,
        'paymentType': paymentType,
      };

  factory LoanPaymentRecord.fromMap(Map<String, dynamic> map) =>
      LoanPaymentRecord(
        id: map['id'] as String,
        loanId: map['loanId'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: map['date'] as String,
        note: map['note'] as String?,
        paymentType: (map['paymentType'] as String?) ?? 'principal',
      );
}

class Loan {
  final String id;
  final LoanType type;
  final String person;
  final double totalAmount;
  final double paidAmount;
  final double paidBeforeApp;
  final bool isInterestOnly;
  final LoanFrequency frequency;
  final int? customIntervalDays;
  final String nextPayDate; // YYYY-MM-DD
  final String startDate; // YYYY-MM-DD
  final double? installmentAmount;
  final bool reminderEnabled;
  final String status; // 'active' | 'settled'
  final String? notes;
  final List<LoanPaymentRecord> payments;

  const Loan({
    required this.id,
    required this.type,
    required this.person,
    required this.totalAmount,
    this.paidAmount = 0.0,
    this.paidBeforeApp = 0.0,
    this.isInterestOnly = false,
    required this.frequency,
    this.customIntervalDays,
    required this.nextPayDate,
    required this.startDate,
    this.installmentAmount,
    this.reminderEnabled = true,
    this.status = 'active',
    this.notes,
    this.payments = const [],
  });

  double get totalInterestPaid => payments
      .where((p) => p.isInterest)
      .fold(0.0, (sum, p) => sum + p.amount);

  double get remainingBalance =>
      (totalAmount - paidAmount).clamp(0.0, totalAmount);

  double get progressRatio =>
      totalAmount > 0 ? (paidAmount / totalAmount).clamp(0.0, 1.0) : 1.0;

  bool get isSettled => status == 'settled' || remainingBalance <= 0;

  int get totalInstallments {
    final inst = installmentAmount ?? remainingBalance;
    if (inst <= 0) return 1;
    return (totalAmount / inst).ceil();
  }

  int get installmentsPaid {
    final inst = installmentAmount ?? remainingBalance;
    if (inst <= 0) return 0;
    return (paidAmount / inst).floor();
  }

  int get installmentsRemaining =>
      (totalInstallments - installmentsPaid).clamp(0, totalInstallments);

  /// Computes estimated payoff date based on frequency & remaining installments
  String get estimatedPayoffDate {
    if (isSettled) return 'Settled';
    if (installmentsRemaining <= 1) return nextPayDate;

    var cur = nextPayDate;
    for (int i = 1; i < installmentsRemaining; i++) {
      cur = AppDateUtils.computeNextPayDate(
        cur,
        frequency,
        customIntervalDays: customIntervalDays ?? 30,
      );
    }
    return cur;
  }

  Loan copyWith({
    String? id,
    LoanType? type,
    String? person,
    double? totalAmount,
    double? paidAmount,
    double? paidBeforeApp,
    bool? isInterestOnly,
    LoanFrequency? frequency,
    int? customIntervalDays,
    String? nextPayDate,
    String? startDate,
    double? installmentAmount,
    bool? reminderEnabled,
    String? status,
    String? notes,
    List<LoanPaymentRecord>? payments,
  }) {
    return Loan(
      id: id ?? this.id,
      type: type ?? this.type,
      person: person ?? this.person,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      paidBeforeApp: paidBeforeApp ?? this.paidBeforeApp,
      isInterestOnly: isInterestOnly ?? this.isInterestOnly,
      frequency: frequency ?? this.frequency,
      customIntervalDays: customIntervalDays ?? this.customIntervalDays,
      nextPayDate: nextPayDate ?? this.nextPayDate,
      startDate: startDate ?? this.startDate,
      installmentAmount: installmentAmount ?? this.installmentAmount,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      payments: payments ?? this.payments,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type == LoanType.borrowed ? 'borrowed' : 'lent',
        'person': person,
        'totalAmount': totalAmount,
        'paidAmount': paidAmount,
        'paidBeforeApp': paidBeforeApp,
        'isInterestOnly': isInterestOnly ? 1 : 0,
        'frequency': frequency.key,
        'customIntervalDays': customIntervalDays,
        'nextPayDate': nextPayDate,
        'startDate': startDate,
        'installmentAmount': installmentAmount,
        'reminderEnabled': reminderEnabled ? 1 : 0,
        'status': status,
        'notes': notes,
      };

  factory Loan.fromMap(Map<String, dynamic> map,
      {List<LoanPaymentRecord> payments = const []}) {
    return Loan(
      id: map['id'] as String,
      type: (map['type'] as String) == 'borrowed'
          ? LoanType.borrowed
          : LoanType.lent,
      person: map['person'] as String,
      totalAmount: (map['totalAmount'] as num).toDouble(),
      paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0.0,
      paidBeforeApp: (map['paidBeforeApp'] as num?)?.toDouble() ?? 0.0,
      isInterestOnly: (map['isInterestOnly'] as int?) == 1,
      frequency: LoanFrequencyExtension.fromString(map['frequency'] as String),
      customIntervalDays: map['customIntervalDays'] as int?,
      nextPayDate: map['nextPayDate'] as String,
      startDate: map['startDate'] as String,
      installmentAmount: (map['installmentAmount'] as num?)?.toDouble(),
      reminderEnabled: (map['reminderEnabled'] as int?) == 1,
      status: (map['status'] as String?) ?? 'active',
      notes: map['notes'] as String?,
      payments: payments,
    );
  }
}

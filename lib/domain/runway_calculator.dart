import 'dart:math';
import '../data/models/loan.dart';
import '../data/models/living_need.dart';
import '../data/models/transaction.dart';
import '../data/models/quick_preset.dart';

class RunwayMetrics {
  final double totalIncome;
  final double totalExpenses;
  final double currentCash; // Have: Sum(Income) - Sum(Expense)
  final double committedDebtDue; // Sum(min(installment, remainingBalance)) for active borrowed loans
  final double monthlyFixedReserve; // User's monthly baseline living needs reserve
  final double totalPendingBorrowedDebt; // Total remaining balance of all active borrowed loans
  final double totalMoneyLentOut; // Total money lent to others waiting to be repaid

  RunwayMetrics({
    required this.totalIncome,
    required this.totalExpenses,
    required this.currentCash,
    required this.committedDebtDue,
    required this.monthlyFixedReserve,
    required this.totalPendingBorrowedDebt,
    required this.totalMoneyLentOut,
  });

  /// Total Committed Obligations (Need) = Upcoming loan dues + Monthly living reserve
  double get committedObligations => committedDebtDue + monthlyFixedReserve;

  /// Safe to Spend = Have - Need (guaranteed >= 0)
  double get safeToSpend => max(0.0, currentCash - committedObligations);

  /// Runway Deficit if Cash < Committed Obligations
  double get runwayDeficit => max(0.0, committedObligations - currentCash);

  /// Has surplus cash runway
  bool get hasSurplus => safeToSpend > 0;
}

class RunwayCalculator {
  RunwayCalculator._();

  static RunwayMetrics calculate({
    required List<Transaction> transactions,
    required List<Loan> loans,
    required UserBudgetConfig budgetConfig,
    List<LivingNeedItem> livingNeeds = const [],
  }) {
    // 1. Calculate Current Cash (Have)
    double totalIncome = 0;
    double totalExpense = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionType.income) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }
    final currentCash = totalIncome - totalExpense;

    // 2. Calculate Active Loan metrics
    double committedDebtDue = 0;
    double totalPendingBorrowedDebt = 0;
    double totalMoneyLentOut = 0;

    for (final loan in loans) {
      if (loan.isSettled) continue;

      if (loan.type == LoanType.borrowed) {
        totalPendingBorrowedDebt += loan.remainingBalance;
        final installment = loan.installmentAmount ?? loan.remainingBalance;
        committedDebtDue += min(installment, loan.remainingBalance);
      } else {
        totalMoneyLentOut += loan.remainingBalance;
      }
    }

    final livingNeedsReserve = livingNeeds.isNotEmpty
        ? livingNeeds.fold(0.0, (sum, item) => sum + item.monthlyReserve)
        : budgetConfig.monthlyFixedExpenseTarget;

    return RunwayMetrics(
      totalIncome: totalIncome,
      totalExpenses: totalExpense,
      currentCash: currentCash,
      committedDebtDue: committedDebtDue,
      monthlyFixedReserve: livingNeedsReserve,
      totalPendingBorrowedDebt: totalPendingBorrowedDebt,
      totalMoneyLentOut: totalMoneyLentOut,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/loan.dart';
import '../../data/models/transaction.dart';
import '../../data/models/wishlist_goal.dart';
import '../../data/models/quick_preset.dart';
import '../../data/database/app_database.dart';
import '../../data/services/notification_service.dart';
import '../../domain/runway_calculator.dart';

class AppState {
  final List<Transaction> transactions;
  final List<Loan> loans;
  final List<WishlistGoal> wishlistGoals;
  final List<QuickLogPreset> quickPresets;
  final UserBudgetConfig budgetConfig;
  final String language; // 'en' | 'ta'
  final ThemeMode themeMode;
  final bool isDataLoaded;

  const AppState({
    this.transactions = const [],
    this.loans = const [],
    this.wishlistGoals = const [],
    this.quickPresets = const [],
    this.budgetConfig = const UserBudgetConfig(),
    this.language = 'en',
    this.themeMode = ThemeMode.dark,
    this.isDataLoaded = false,
  });

  RunwayMetrics get metrics => RunwayCalculator.calculate(
        transactions: transactions,
        loans: loans,
        budgetConfig: budgetConfig,
      );

  AppState copyWith({
    List<Transaction>? transactions,
    List<Loan>? loans,
    List<WishlistGoal>? wishlistGoals,
    List<QuickLogPreset>? quickPresets,
    UserBudgetConfig? budgetConfig,
    String? language,
    ThemeMode? themeMode,
    bool? isDataLoaded,
  }) {
    return AppState(
      transactions: transactions ?? this.transactions,
      loans: loans ?? this.loans,
      wishlistGoals: wishlistGoals ?? this.wishlistGoals,
      quickPresets: quickPresets ?? this.quickPresets,
      budgetConfig: budgetConfig ?? this.budgetConfig,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      isDataLoaded: isDataLoaded ?? this.isDataLoaded,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  final AppDatabase _db = AppDatabase.instance;

  AppStateNotifier() : super(const AppState()) {
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    final transactions = await _db.getAllTransactions();
    final loans = await _db.getAllLoans();
    final wishlist = await _db.getAllWishlistGoals();
    final presets = await _db.getAllQuickPresets();

    final savedLang = await _db.getSetting('language') ?? 'en';
    final savedTheme = await _db.getSetting('theme_mode') ?? 'dark';
    final savedBudgetStr = await _db.getSetting('monthly_fixed_expense_target') ?? '15000';
    final savedBudget = double.tryParse(savedBudgetStr) ?? 15000.0;

    state = state.copyWith(
      transactions: transactions,
      loans: loans,
      wishlistGoals: wishlist,
      quickPresets: presets,
      language: savedLang,
      themeMode: savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark,
      budgetConfig: UserBudgetConfig(monthlyFixedExpenseTarget: savedBudget),
      isDataLoaded: true,
    );

    // Sync silent notification triggers
    NotificationService.instance.syncSilentLoanReminders(loans, language: savedLang);
  }

  // --- Transactions ---
  Future<void> addTransaction(Transaction tx) async {
    await _db.insertTransaction(tx);
    state = state.copyWith(
      transactions: [tx, ...state.transactions],
    );
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    state = state.copyWith(
      transactions: state.transactions.where((t) => t.id != id).toList(),
    );
  }

  // --- Loans ---
  Future<void> addLoan(Loan loan) async {
    await _db.insertLoan(loan);
    final updatedLoans = [...state.loans, loan];
    state = state.copyWith(loans: updatedLoans);
    NotificationService.instance.syncSilentLoanReminders(updatedLoans, language: state.language);
  }

  Future<void> updateLoan(Loan loan) async {
    await _db.updateLoan(loan);
    final updatedLoans = state.loans.map((l) => l.id == loan.id ? loan : l).toList();
    state = state.copyWith(loans: updatedLoans);
    NotificationService.instance.syncSilentLoanReminders(updatedLoans, language: state.language);
  }

  Future<void> deleteLoan(String id) async {
    await _db.deleteLoan(id);
    final updatedLoans = state.loans.where((l) => l.id != id).toList();
    state = state.copyWith(loans: updatedLoans);
    NotificationService.instance.syncSilentLoanReminders(updatedLoans, language: state.language);
  }

  Future<void> recordPayment(String loanId, double amount, String date, String? note) async {
    await _db.recordPayment(loanId, amount, date, note);
    // Reload loans to refresh calculations
    final loans = await _db.getAllLoans();
    state = state.copyWith(loans: loans);
    NotificationService.instance.syncSilentLoanReminders(loans, language: state.language);
  }

  // --- Wishlist ---
  Future<void> addWishlistGoal(WishlistGoal goal) async {
    await _db.insertWishlistGoal(goal);
    state = state.copyWith(wishlistGoals: [...state.wishlistGoals, goal]);
  }

  Future<void> toggleWishlistGoal(WishlistGoal goal) async {
    final updated = goal.copyWith(isPurchased: !goal.isPurchased);
    await _db.updateWishlistGoal(updated);
    state = state.copyWith(
      wishlistGoals: state.wishlistGoals.map((g) => g.id == goal.id ? updated : g).toList(),
    );
  }

  Future<void> deleteWishlistGoal(String id) async {
    await _db.deleteWishlistGoal(id);
    state = state.copyWith(
      wishlistGoals: state.wishlistGoals.where((g) => g.id != id).toList(),
    );
  }

  // --- Preferences ---
  Future<void> setLanguage(String lang) async {
    await _db.setSetting('language', lang);
    state = state.copyWith(language: lang);
    NotificationService.instance.syncSilentLoanReminders(state.loans, language: lang);
  }

  Future<void> toggleThemeMode() async {
    final newMode = state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _db.setSetting('theme_mode', newMode == ThemeMode.light ? 'light' : 'dark');
    state = state.copyWith(themeMode: newMode);
  }

  Future<void> setMonthlyFixedBudget(double budget) async {
    await _db.setSetting('monthly_fixed_expense_target', budget.toString());
    state = state.copyWith(
      budgetConfig: UserBudgetConfig(monthlyFixedExpenseTarget: budget),
    );
  }
}

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});

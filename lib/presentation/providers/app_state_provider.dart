import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../data/models/living_need.dart';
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
  final List<CategoryItem> categories;
  final List<LivingNeedItem> livingNeeds;
  final UserBudgetConfig budgetConfig;
  final String language; // 'en' | 'ta'
  final ThemeMode themeMode;
  final bool isDataLoaded;

  const AppState({
    this.transactions = const [],
    this.loans = const [],
    this.wishlistGoals = const [],
    this.quickPresets = const [],
    this.categories = const [],
    this.livingNeeds = const [],
    this.budgetConfig = const UserBudgetConfig(monthlyFixedExpenseTarget: 0.0),
    this.language = 'ta',
    this.themeMode = ThemeMode.dark,
    this.isDataLoaded = false,
  });

  List<CategoryItem> get incomeCategories =>
      categories.where((c) => c.type == TransactionType.income).toList();

  List<CategoryItem> get expenseCategories =>
      categories.where((c) => c.type == TransactionType.expense).toList();

  RunwayMetrics get metrics => RunwayCalculator.calculate(
        transactions: transactions,
        loans: loans,
        budgetConfig: budgetConfig,
        livingNeeds: livingNeeds,
      );

  List<Loan> get upcomingLoanAlerts {
    return loans
        .where((l) => !l.isSettled)
        .where((l) => AppDateUtils.getDaysRemaining(l.nextPayDate) <= 7)
        .toList()
      ..sort((a, b) => AppDateUtils.getDaysRemaining(a.nextPayDate)
          .compareTo(AppDateUtils.getDaysRemaining(b.nextPayDate)));
  }

  int get urgentLoanCount => upcomingLoanAlerts.length;

  AppState copyWith({
    List<Transaction>? transactions,
    List<Loan>? loans,
    List<WishlistGoal>? wishlistGoals,
    List<QuickLogPreset>? quickPresets,
    List<CategoryItem>? categories,
    List<LivingNeedItem>? livingNeeds,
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
      categories: categories ?? this.categories,
      livingNeeds: livingNeeds ?? this.livingNeeds,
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
    final categories = await _db.getAllCategories();
    final livingNeeds = await _db.getAllLivingNeeds();

    final savedLang = await _db.getSetting('language') ?? 'ta';
    final savedTheme = await _db.getSetting('theme_mode') ?? 'dark';
    final savedBudgetStr = await _db.getSetting('monthly_fixed_expense_target') ?? '0';
    final savedBudget = double.tryParse(savedBudgetStr) ?? 0.0;

    state = state.copyWith(
      transactions: transactions,
      loans: loans,
      wishlistGoals: wishlist,
      quickPresets: presets,
      categories: categories,
      livingNeeds: livingNeeds,
      language: savedLang,
      themeMode: savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark,
      budgetConfig: UserBudgetConfig(monthlyFixedExpenseTarget: savedBudget),
      isDataLoaded: true,
    );

    // Sync silent notification triggers
    NotificationService.instance.syncSilentLoanReminders(loans, language: savedLang);
  }

  // --- Reset All Data ---
  Future<void> resetAllData() async {
    await _db.resetAllData();
    await loadInitialData();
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

  Future<void> recordPayment(
    String loanId,
    double amount,
    String date,
    String? note, {
    bool isPrincipalPayment = true,
  }) async {
    await _db.recordPayment(
      loanId,
      amount,
      date,
      note,
      isPrincipalPayment: isPrincipalPayment,
    );
    // Reload loans to refresh calculations
    final loans = await _db.getAllLoans();
    state = state.copyWith(loans: loans);
    NotificationService.instance.syncSilentLoanReminders(loans, language: state.language);

    // Also automatically log as a transaction in cashflow ledger like React Native app!
    final targetLoan = state.loans.firstWhere((l) => l.id == loanId, orElse: () => loans.first);
    final isLent = targetLoan.type == LoanType.lent;
    final String title;
    if (!isPrincipalPayment) {
      title = isLent
          ? 'Interest Received from ${targetLoan.person}'
          : 'Interest Paid to ${targetLoan.person}';
    } else {
      title = isLent
          ? 'Loan Repayment from ${targetLoan.person}'
          : 'Loan Repayment to ${targetLoan.person}';
    }

    final tx = Transaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      type: isLent ? TransactionType.income : TransactionType.expense,
      categoryId: isLent ? 'cat-inc-loan' : 'cat-exp-loan',
      categoryName: isLent ? 'Loan Received Back' : 'Loan Repaid (Debt)',
      categoryIcon: 'credit-card',
      title: title,
      amount: amount,
      date: date,
      notes: note,
    );
    await addTransaction(tx);
  }

  // --- Living Needs (Cyclic Essentials) ---
  Future<void> addLivingNeed(LivingNeedItem item) async {
    await _db.insertLivingNeed(item);
    state = state.copyWith(livingNeeds: [...state.livingNeeds, item]);
  }

  Future<void> updateLivingNeed(LivingNeedItem item) async {
    await _db.updateLivingNeed(item);
    state = state.copyWith(
      livingNeeds: state.livingNeeds.map((n) => n.id == item.id ? item : n).toList(),
    );
  }

  Future<void> deleteLivingNeed(String id) async {
    await _db.deleteLivingNeed(id);
    state = state.copyWith(
      livingNeeds: state.livingNeeds.where((n) => n.id != id).toList(),
    );
  }

  // --- Categories ---
  Future<void> addCategory(String type, String name, String icon) async {
    final txType = TransactionTypeExtension.fromString(type);
    final newCat = CategoryItem(
      id: 'cat-$type-${DateTime.now().millisecondsSinceEpoch}',
      type: txType,
      name: name.trim(),
      icon: icon.isEmpty ? 'tag' : icon,
      isDefault: false,
    );
    await _db.insertCategory(newCat);
    state = state.copyWith(categories: [...state.categories, newCat]);
  }

  Future<void> deleteCategory(String type, String id) async {
    await _db.deleteCategory(id);
    state = state.copyWith(
      categories: state.categories.where((c) => c.id != id).toList(),
    );
  }

  // --- Quick Presets ---
  Future<void> addQuickLogPreset(QuickLogPreset preset) async {
    await _db.insertQuickPreset(preset);
    state = state.copyWith(quickPresets: [...state.quickPresets, preset]);
  }

  Future<void> deleteQuickLogPreset(String id) async {
    await _db.deleteQuickPreset(id);
    state = state.copyWith(
      quickPresets: state.quickPresets.where((p) => p.id != id).toList(),
    );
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

  Future<void> purchaseWishlistGoal(String id) async {
    final goal = state.wishlistGoals.firstWhere((g) => g.id == id);
    // 1. Log transaction
    final tx = Transaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      type: TransactionType.expense,
      categoryId: 'cat-exp-other',
      categoryName: 'Personal Spending',
      categoryIcon: goal.icon ?? 'shopping-bag',
      title: goal.title,
      amount: goal.targetAmount,
      date: AppDateUtils.getTodayDateString(),
      notes: goal.notes ?? 'Purchased from safe surplus',
    );
    await addTransaction(tx);

    // 2. Mark goal as purchased
    final updated = goal.copyWith(
      isPurchased: true,
      purchasedDate: AppDateUtils.getTodayDateString(),
    );
    await _db.updateWishlistGoal(updated);
    state = state.copyWith(
      wishlistGoals: state.wishlistGoals.map((g) => g.id == id ? updated : g).toList(),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/loan.dart';
import '../../data/models/transaction.dart';
import '../providers/app_state_provider.dart';
import '../widgets/app_header.dart';
import '../widgets/bottom_nav_bar.dart';
import 'overview_screen.dart';
import 'loans_screen.dart';
import 'finance_screen.dart';
import '../modals/record_payment_modal.dart';
import '../modals/add_loan_modal.dart';
import '../modals/add_transaction_modal.dart';
import '../modals/settings_modal.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _showRecordPaymentModal(Loan loan) {
    final state = ref.read(appStateProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => RecordPaymentModal(
        loan: loan,
        language: state.language,
        onRecord: (amount, date, note) {
          ref.read(appStateProvider.notifier).recordPayment(loan.id, amount, date, note);
        },
      ),
    );
  }

  void _showAddLoanModal() {
    final state = ref.read(appStateProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => AddLoanModal(
        language: state.language,
        onAddLoan: (loan) {
          ref.read(appStateProvider.notifier).addLoan(loan);
        },
      ),
    );
  }

  void _showAddTransactionModal({
    TransactionType type = TransactionType.income,
    String categoryName = 'Salary / Wages',
  }) {
    final state = ref.read(appStateProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => AddTransactionModal(
        language: state.language,
        initialType: type,
        initialCategoryName: categoryName,
        incomeCategories: state.incomeCategories,
        expenseCategories: state.expenseCategories,
        onAddTransaction: (tx) {
          ref.read(appStateProvider.notifier).addTransaction(tx);
        },
      ),
    );
  }

  void _showSettingsModal() {
    final state = ref.read(appStateProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => SettingsModal(
        currentLanguage: state.language,
        currentThemeMode: state.themeMode,
        currentMonthlyBudget: state.budgetConfig.monthlyFixedExpenseTarget,
        presets: state.quickPresets,
        incomeCategories: state.incomeCategories,
        expenseCategories: state.expenseCategories,
        onLanguageChanged: (lang) {
          ref.read(appStateProvider.notifier).setLanguage(lang);
        },
        onToggleTheme: () {
          ref.read(appStateProvider.notifier).toggleThemeMode();
        },
        onBudgetChanged: (budget) {
          ref.read(appStateProvider.notifier).setMonthlyFixedBudget(budget);
        },
        onAddPreset: (preset) {
          ref.read(appStateProvider.notifier).addQuickLogPreset(preset);
        },
        onDeletePreset: (id) {
          ref.read(appStateProvider.notifier).deleteQuickLogPreset(id);
        },
        onAddCategory: (type, name, icon) {
          ref.read(appStateProvider.notifier).addCategory(type, name, icon);
        },
        onDeleteCategory: (type, id) {
          ref.read(appStateProvider.notifier).deleteCategory(type, id);
        },
        onResetAllData: () {
          ref.read(appStateProvider.notifier).resetAllData();
        },
        onDatabaseRestored: () {
          ref.read(appStateProvider.notifier).loadInitialData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            AppHeader(
              language: state.language,
              isDark: state.themeMode == ThemeMode.dark,
              onToggleTheme: () {
                ref.read(appStateProvider.notifier).toggleThemeMode();
              },
              onOpenSettings: _showSettingsModal,
            ),

            // Horizontal Tab Pager
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                children: [
                  OverviewScreen(
                    onRecordLoanPayment: _showRecordPaymentModal,
                    onNavigateTab: _onTabTapped,
                  ),
                  LoansScreen(
                    onAddLoan: _showAddLoanModal,
                    onRecordPayment: _showRecordPaymentModal,
                  ),
                  FinanceScreen(
                    onAddTransaction: () => _showAddTransactionModal(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        language: state.language,
        urgentLoanCount: state.urgentLoanCount,
        onTap: _onTabTapped,
      ),
    );
  }
}

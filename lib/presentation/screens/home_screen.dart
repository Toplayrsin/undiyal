import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../data/models/wishlist_goal.dart';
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
    showModalBottomSheet(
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
    showModalBottomSheet(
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

  void _showAddTransactionModal() {
    final state = ref.read(appStateProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => AddTransactionModal(
        language: state.language,
        onAddTransaction: (tx) {
          ref.read(appStateProvider.notifier).addTransaction(tx);
        },
      ),
    );
  }

  void _showSettingsModal() {
    final state = ref.read(appStateProvider);
    showModalBottomSheet(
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
        onLanguageChanged: (lang) {
          ref.read(appStateProvider.notifier).setLanguage(lang);
        },
        onToggleTheme: () {
          ref.read(appStateProvider.notifier).toggleThemeMode();
        },
        onBudgetChanged: (budget) {
          ref.read(appStateProvider.notifier).setMonthlyFixedBudget(budget);
        },
        onDatabaseRestored: () {
          ref.read(appStateProvider.notifier).loadInitialData();
        },
      ),
    );
  }

  void _showAddWishlistGoalDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final colors = context.colors;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusLg)),
        title: Text('New Wishlist Goal', style: TextStyle(color: colors.textPrimary, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Item Name (e.g. SSD, Helmet)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Target Amount (₹)', prefixText: '₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text.trim();
              final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
              if (title.isNotEmpty && amount > 0) {
                final goal = WishlistGoal(
                  id: 'goal_${DateTime.now().millisecondsSinceEpoch}',
                  title: title,
                  targetAmount: amount,
                );
                ref.read(appStateProvider.notifier).addWishlistGoal(goal);
                Navigator.of(ctx).pop();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: colors.accent, foregroundColor: AppPalette.mistWhite),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;

    // Check if there is an urgent borrowed loan due today or overdue
    final hasUrgent = state.loans.any((l) =>
        l.type == LoanType.borrowed &&
        !l.isSettled &&
        AppDateUtils.getDaysRemaining(l.nextPayDate) <= 0);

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
                    onAddWishlistGoal: _showAddWishlistGoalDialog,
                  ),
                  LoansScreen(
                    onAddLoan: _showAddLoanModal,
                    onRecordPayment: _showRecordPaymentModal,
                  ),
                  FinanceScreen(
                    onAddTransaction: _showAddTransactionModal,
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
        hasUrgentLoan: hasUrgent,
        onTap: _onTabTapped,
      ),
    );
  }
}

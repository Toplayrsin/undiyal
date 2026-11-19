import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';
import '../modals/add_transaction_modal.dart';
import '../modals/delete_confirm_modal.dart';
import '../providers/app_state_provider.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  final VoidCallback onAddTransaction;

  const FinanceScreen({
    super.key,
    required this.onAddTransaction,
  });

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  String _activeFilter = 'all'; // 'all' | 'income' | 'expense'

  void _openAddModal({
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

  void _confirmDelete(Transaction tx) {
    final state = ref.read(appStateProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusLg)),
      ),
      builder: (_) => DeleteConfirmModal(
        transaction: tx,
        language: state.language,
        onConfirm: () {
          ref.read(appStateProvider.notifier).deleteTransaction(tx.id);
        },
      ),
    );
  }

  IconData _resolveCategoryIcon(String iconName) {
    switch (iconName) {
      case 'briefcase':
        return FeatherIcons.briefcase;
      case 'trending-up':
        return FeatherIcons.trendingUp;
      case 'shopping-bag':
        return FeatherIcons.shoppingBag;
      case 'credit-card':
        return FeatherIcons.creditCard;
      case 'plus-circle':
        return FeatherIcons.plusCircle;
      case 'shopping-cart':
        return FeatherIcons.shoppingCart;
      case 'home':
        return FeatherIcons.home;
      case 'users':
        return FeatherIcons.users;
      case 'compass':
        return FeatherIcons.compass;
      case 'zap':
        return FeatherIcons.zap;
      case 'activity':
        return FeatherIcons.activity;
      case 'user':
        return FeatherIcons.user;
      case 'coffee':
        return FeatherIcons.coffee;
      default:
        return FeatherIcons.tag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;

    final filteredTransactions = state.transactions.where((tx) {
      if (_activeFilter == 'all') return true;
      if (_activeFilter == 'income') return tx.type == TransactionType.income;
      return tx.type == TransactionType.expense;
    }).toList();

    return Scaffold(
      backgroundColor: colors.background,
      body: ListView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 90),
        children: [
          // 1. Top Banner Stats: Matching Loans & Debts dashboard structure
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: Column(
              children: [
                // [Cash in Hand] Hero
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(FeatherIcons.dollarSign, size: 13, color: colors.accent),
                        const SizedBox(width: 4),
                        Text(
                          AppTranslations.get('how_much_i_have', lang),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${CurrencyFormatter.formatNumber(state.metrics.currentCash.round())}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslations.get('overall_balance_sub', lang),
                      style: TextStyle(fontSize: 11, color: colors.textSecondary),
                    ),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  height: 1,
                  color: colors.borderSubtle,
                ),

                // Dual Columns: [Total Income] | [Total Expenses]
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(FeatherIcons.arrowDownLeft, size: 12, color: colors.accent),
                              const SizedBox(width: 4),
                              Text(
                                AppTranslations.get('personal_income', lang),
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '+₹${CurrencyFormatter.formatNumber(state.metrics.totalIncome.round())}',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.accent),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            AppTranslations.get('personal_income_sub', lang),
                            style: TextStyle(fontSize: 10, color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 40, color: colors.border),
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(FeatherIcons.arrowUpRight, size: 12, color: colors.secondary),
                              const SizedBox(width: 4),
                              Text(
                                AppTranslations.get('personal_expenses', lang),
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '-₹${CurrencyFormatter.formatNumber(state.metrics.totalExpenses.round())}',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.secondary),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            AppTranslations.get('personal_expenses_sub', lang),
                            style: TextStyle(fontSize: 10, color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Section Header with "+ Add Entry" Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppTranslations.get('personal_hub_title', lang),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslations.get('personal_hub_sub', lang),
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _openAddModal(type: TransactionType.income, categoryName: 'Salary / Wages'),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    border: Border.all(color: colors.border, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(FeatherIcons.plus, size: 13, color: colors.accent),
                      const SizedBox(width: 4),
                      Text(
                        AppTranslations.get('add_entry_btn', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3. 1-Tap Quick Entry Cards (2-Column Grid)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppTranslations.get('quick_entry_title', lang),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
              ),
              Text(
                AppTranslations.get('tap_to_open_popup', lang),
                style: TextStyle(fontSize: 10, color: colors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildQuickEntryCard(
                  icon: FeatherIcons.briefcase,
                  iconColor: colors.accent,
                  iconBg: colors.accentDim,
                  title: AppTranslations.get('quick_shop_title', lang),
                  subtitle: AppTranslations.get('quick_shop_sub', lang),
                  subColor: colors.accent,
                  colors: colors,
                  onTap: () => _openAddModal(type: TransactionType.income, categoryName: 'Salary / Wages'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickEntryCard(
                  icon: FeatherIcons.shoppingCart,
                  iconColor: colors.secondary,
                  iconBg: colors.secondaryDim,
                  title: AppTranslations.get('quick_home_title', lang),
                  subtitle: AppTranslations.get('quick_home_sub', lang),
                  subColor: colors.secondary,
                  colors: colors,
                  onTap: () => _openAddModal(type: TransactionType.expense, categoryName: 'Food & Groceries'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildQuickEntryCard(
                  icon: FeatherIcons.users,
                  iconColor: colors.secondary,
                  iconBg: colors.secondaryDim,
                  title: AppTranslations.get('quick_family_title', lang),
                  subtitle: AppTranslations.get('quick_family_sub', lang),
                  subColor: colors.secondary,
                  colors: colors,
                  onTap: () => _openAddModal(type: TransactionType.expense, categoryName: 'Family Support'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuickEntryCard(
                  icon: FeatherIcons.compass,
                  iconColor: colors.secondary,
                  iconBg: colors.secondaryDim,
                  title: AppTranslations.get('quick_transport_title', lang),
                  subtitle: AppTranslations.get('quick_transport_sub', lang),
                  subColor: colors.secondary,
                  colors: colors,
                  onTap: () => _openAddModal(type: TransactionType.expense, categoryName: 'Transport & Commute'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4. Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('all', AppTranslations.get('filter_all_personal', lang, params: {'count': '${state.transactions.length}'}), colors),
                const SizedBox(width: 6),
                _buildFilterChip('income', AppTranslations.get('filter_earnings', lang), colors),
                const SizedBox(width: 6),
                _buildFilterChip('expense', AppTranslations.get('filter_expenses', lang), colors),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 5. Transactions List
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: filteredTransactions.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(FeatherIcons.inbox, size: 20, color: colors.textMuted),
                        const SizedBox(height: 4),
                        Text(
                          AppTranslations.get('no_personal_tx', lang),
                          style: TextStyle(fontSize: 12, color: colors.textMuted),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: filteredTransactions.map((tx) {
                      final isIncome = tx.type == TransactionType.income;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: colors.borderSubtle, width: 1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: colors.surfaceSubtle,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                _resolveCategoryIcon(tx.categoryIcon),
                                size: 15,
                                color: isIncome ? colors.accent : colors.secondary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textPrimary),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${AppDateUtils.formatFriendlyDate(tx.date)} • ${tx.categoryName}${tx.notes != null && tx.notes!.isNotEmpty ? ' • ${tx.notes}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${isIncome ? '+' : '-'}₹${CurrencyFormatter.formatNumber(tx.amount.round())}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isIncome ? colors.accent : colors.secondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                InkWell(
                                  onTap: () => _confirmDelete(tx),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    child: const Icon(FeatherIcons.trash2, size: 13, color: AppPalette.destructive),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddModal(type: TransactionType.income, categoryName: 'Salary / Wages'),
        backgroundColor: colors.accent,
        foregroundColor: colors.isDark ? colors.background : Colors.white,
        child: const Icon(FeatherIcons.plus, size: 24),
      ),
    );
  }

  Widget _buildQuickEntryCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required Color subColor,
    required UntiyalThemeColors colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(icon, size: 15, color: iconColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textPrimary),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, UntiyalThemeColors colors) {
    final isSelected = _activeFilter == key;
    return InkWell(
      onTap: () => setState(() => _activeFilter = key),
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.surfaceElevated : colors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(
            color: isSelected ? colors.accent : colors.borderSubtle,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isSelected ? colors.textPrimary : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';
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
  String _filter = 'all'; // 'all' | 'income' | 'expense'

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;

    final transactions = state.transactions.where((tx) {
      if (_filter == 'income') return tx.type == TransactionType.income;
      if (_filter == 'expense') return tx.type == TransactionType.expense;
      return true;
    }).toList();

    double totalIncome = 0;
    double totalExpense = 0;
    for (final tx in state.transactions) {
      if (tx.type == TransactionType.income) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddTransaction,
        backgroundColor: colors.accent,
        foregroundColor: AppPalette.mistWhite,
        icon: const Icon(FeatherIcons.plus, size: 18),
        label: Text(
          AppTranslations.get('add_entry_btn', lang),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        children: [
          // Income vs Expense Cards
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: AppDimensions.cardPadding,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(FeatherIcons.arrowDownLeft, size: 14, color: colors.accent),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('total_income', lang),
                            style: TextStyle(fontSize: 11, color: colors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.format(totalIncome),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: AppDimensions.cardPadding,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(FeatherIcons.arrowUpRight, size: 14, color: colors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('total_expenses', lang),
                            style: TextStyle(fontSize: 11, color: colors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatter.format(totalExpense),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter Chips
          Row(
            children: [
              _FilterChip(
                label: '${AppTranslations.get('filter_all', lang)} (${state.transactions.length})',
                isSelected: _filter == 'all',
                onTap: () => setState(() => _filter = 'all'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: AppTranslations.get('filter_income', lang),
                isSelected: _filter == 'income',
                onTap: () => setState(() => _filter = 'income'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: AppTranslations.get('filter_expenses', lang),
                isSelected: _filter == 'expense',
                onTap: () => setState(() => _filter = 'expense'),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Ledger Feed
          if (transactions.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              ),
              child: Center(
                child: Text(
                  AppTranslations.get('no_activity_yet', lang),
                  style: TextStyle(fontSize: 13, color: colors.textMuted),
                ),
              ),
            )
          else
            ...transactions.map((tx) {
              final isIncome = tx.type == TransactionType.income;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: isIncome ? colors.cardIncome : colors.cardExpense,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      ),
                      child: Icon(
                        isIncome ? FeatherIcons.arrowDownLeft : FeatherIcons.arrowUpRight,
                        size: 16,
                        color: isIncome ? colors.accent : colors.secondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            '${tx.categoryName} • ${AppDateUtils.formatDisplayDate(tx.date)}',
                            style: TextStyle(fontSize: 11, color: colors.textFaint),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${isIncome ? '+' : '-'}${CurrencyFormatter.format(tx.amount)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isIncome ? colors.accent : colors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(FeatherIcons.trash2, size: 14),
                      color: colors.textFaint,
                      onPressed: () {
                        ref.read(appStateProvider.notifier).deleteTransaction(tx.id);
                      },
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent : colors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(
            color: isSelected ? colors.accent : colors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppPalette.mistWhite : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}

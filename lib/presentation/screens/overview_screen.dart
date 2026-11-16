import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../data/models/quick_preset.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';
import '../providers/app_state_provider.dart';
import '../widgets/loan_reminder_banner.dart';
import '../widgets/quick_log_bar.dart';
import '../widgets/safe_to_spend_card.dart';

class OverviewScreen extends ConsumerWidget {
  final void Function(Loan loan) onRecordLoanPayment;
  final VoidCallback onAddWishlistGoal;

  const OverviewScreen({
    super.key,
    required this.onRecordLoanPayment,
    required this.onAddWishlistGoal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      children: [
        // 1. Urgent Loan Due Alert Banner
        LoanReminderBanner(
          loans: state.loans,
          language: lang,
          onRecordPayment: onRecordLoanPayment,
        ),

        // 2. Safe to Spend Runway Card
        SafeToSpendCard(
          metrics: state.metrics,
          language: lang,
        ),
        const SizedBox(height: 20),

        // 3. 1-Tap Daily Quick Log Bar
        QuickLogBar(
          presets: state.quickPresets,
          language: lang,
          onPresetTap: (QuickLogPreset preset) {
            final tx = Transaction(
              id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
              type: preset.type,
              categoryId: preset.categoryId ?? 'quick_entry',
              categoryName: preset.categoryName ?? preset.title,
              categoryIcon: preset.icon,
              title: preset.title,
              amount: preset.amount,
              date: AppDateUtils.getTodayDateString(),
            );
            ref.read(appStateProvider.notifier).addTransaction(tx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Logged ${preset.title} (${CurrencyFormatter.format(preset.amount)})'),
                duration: const Duration(seconds: 1),
                backgroundColor: colors.surfaceElevated,
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        // 4. Wishlist & Savings Goals Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppTranslations.get('wishlist_title', lang),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            IconButton(
              onPressed: onAddWishlistGoal,
              icon: const Icon(FeatherIcons.plus, size: 18),
              constraints: const BoxConstraints(
                minWidth: AppDimensions.minTouchTarget,
                minHeight: AppDimensions.minTouchTarget,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (state.wishlistGoals.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Text(
              'No goals added yet. Tap + to add target purchases (e.g. SSD, Helmet).',
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          )
        else
          ...state.wishlistGoals.map((goal) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: colors.borderSubtle),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: goal.isPurchased,
                    activeColor: colors.accent,
                    onChanged: (_) {
                      ref.read(appStateProvider.notifier).toggleWishlistGoal(goal);
                    },
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      goal.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: goal.isPurchased ? TextDecoration.lineThrough : null,
                        color: goal.isPurchased ? colors.textFaint : colors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(goal.targetAmount),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 24),

        // 5. Recent Activity
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppTranslations.get('recent_activity', lang),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (state.transactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Text(
              AppTranslations.get('no_activity_yet', lang),
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          )
        else
          ...state.transactions.take(5).map((tx) {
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
                    width: 32,
                    height: 32,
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
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          AppDateUtils.formatDisplayDate(tx.date),
                          style: TextStyle(fontSize: 11, color: colors.textFaint),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${isIncome ? '+' : '-'}${CurrencyFormatter.format(tx.amount)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isIncome ? colors.accent : colors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 32),
      ],
    );
  }
}

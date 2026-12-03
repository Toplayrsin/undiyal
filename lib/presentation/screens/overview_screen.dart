import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';
import '../modals/living_needs_modal.dart';
import '../providers/app_state_provider.dart';
import '../widgets/loan_reminder_card.dart';
import '../widgets/safe_to_spend_card.dart';
import '../widgets/wishlist_card.dart';

class OverviewScreen extends ConsumerWidget {
  final void Function(Loan loan) onRecordLoanPayment;
  final void Function(int tabIndex) onNavigateTab;

  const OverviewScreen({
    super.key,
    required this.onRecordLoanPayment,
    required this.onNavigateTab,
  });

  IconData _resolvePresetIcon(String iconName) {
    switch (iconName) {
      case 'coffee':
        return FeatherIcons.coffee;
      case 'shopping-cart':
        return FeatherIcons.shoppingCart;
      case 'compass':
        return FeatherIcons.compass;
      case 'briefcase':
        return FeatherIcons.briefcase;
      case 'zap':
        return FeatherIcons.zap;
      case 'smartphone':
        return FeatherIcons.smartphone;
      case 'shield':
        return FeatherIcons.shield;
      case 'hard-drive':
        return FeatherIcons.hardDrive;
      case 'home':
        return FeatherIcons.home;
      case 'gift':
        return FeatherIcons.gift;
      case 'tool':
        return FeatherIcons.settings;
      case 'phone':
        return FeatherIcons.phone;
      case 'wifi':
        return FeatherIcons.wifi;
      case 'users':
        return FeatherIcons.users;
      default:
        return FeatherIcons.tag;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;
    final todayStr = AppDateUtils.getTodayDateString();

    final todayTransactions = state.transactions.where((t) => t.date == todayStr).toList();
    final todayEarnings = todayTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final todaySpent = todayTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        // 1. Stress-Free Safe to Spend Runway Card
        SafeToSpendCard(
          metrics: state.metrics,
          language: lang,
          onTapLivingReserve: () {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: colors.surfaceElevated,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
              ),
              builder: (_) => const LivingNeedsModal(),
            );
          },
        ),

        // 2. Custom Loan Repayment Reminder Card (Who, When, How Much, How Long)
        LoanReminderCard(
          urgentLoans: state.upcomingLoanAlerts,
          language: lang,
          onRecordPayment: onRecordLoanPayment,
          onViewAllLoans: () => onNavigateTab(1),
        ),

        // 3. Today's Cash Flow Snapshot
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppTranslations.get('todays_cash_flow', lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${AppDateUtils.formatFriendlyDate(todayStr)} • ${AppTranslations.get('app_subtitle', lang)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => onNavigateTab(2),
                    child: Row(
                      children: [
                        Text(
                          AppTranslations.get('full_ledger_link', lang),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                        ),
                        const SizedBox(width: 2),
                        Icon(FeatherIcons.chevronRight, size: 13, color: colors.accent),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  // Earned Today
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: colors.borderSubtle, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(FeatherIcons.arrowDownLeft, size: 12, color: colors.accent),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  AppTranslations.get('earned_today', lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: colors.textMuted),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+₹${CurrencyFormatter.formatNumber(todayEarnings.round())}',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.accent),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Spent Today
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: colors.borderSubtle, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(FeatherIcons.arrowUpRight, size: 12, color: colors.secondary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  AppTranslations.get('spent_today', lang),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: colors.textMuted),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '-₹${CurrencyFormatter.formatNumber(todaySpent.round())}',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 4. Quick 1-Tap Log Chips
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppTranslations.get('quick_1tap_log', lang),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                AppTranslations.get('quick_log_sub', lang),
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
              const SizedBox(height: 10),

              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = (constraints.maxWidth - 8) / 2;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.quickPresets.map((preset) {
                      final isIncome = preset.type == TransactionType.income;
                      return SizedBox(
                        width: itemWidth,
                        child: InkWell(
                          onTap: () {
                            final tx = Transaction(
                              id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
                              type: preset.type,
                              categoryId: preset.categoryId ?? (isIncome ? 'cat-inc-salary' : 'cat-exp-other'),
                              categoryName: preset.categoryName ?? (isIncome ? 'Income' : 'Personal Spending'),
                              categoryIcon: preset.icon,
                              title: preset.title,
                              amount: preset.amount,
                              date: todayStr,
                            );
                            ref.read(appStateProvider.notifier).addTransaction(tx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Logged ${preset.title} (₹${CurrencyFormatter.formatNumber(preset.amount.round())})'),
                                duration: const Duration(milliseconds: 1200),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              border: Border.all(color: colors.border, width: 1),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _resolvePresetIcon(preset.icon),
                                  size: 13,
                                  color: isIncome ? colors.accent : colors.secondary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${preset.title} (₹${CurrencyFormatter.formatNumber(preset.amount.round())})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),

        // 5. Wishlist & One-Time Goals
        WishlistCard(
          goals: state.wishlistGoals,
          safeToSpend: state.metrics.safeToSpend,
          language: lang,
          onAddGoal: (goal) => ref.read(appStateProvider.notifier).addWishlistGoal(goal),
          onDeleteGoal: (id) => ref.read(appStateProvider.notifier).deleteWishlistGoal(id),
          onPurchaseGoal: (id) => ref.read(appStateProvider.notifier).purchaseWishlistGoal(id),
        ),

        // 6. Recent Activity
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppTranslations.get('recent_activity', lang),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                  ),
                  InkWell(
                    onTap: () => onNavigateTab(2),
                    child: Text(
                      AppTranslations.get('view_all_arrow', lang),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (state.transactions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    AppTranslations.get('no_activity_yet', lang),
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                )
              else
                ...state.transactions.take(4).map((tx) {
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
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isIncome ? FeatherIcons.arrowDownLeft : FeatherIcons.arrowUpRight,
                            size: 12,
                            color: isIncome ? colors.accent : colors.secondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                AppDateUtils.formatFriendlyDate(tx.date),
                                style: TextStyle(fontSize: 10, color: colors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${isIncome ? '+' : '-'}₹${CurrencyFormatter.formatNumber(tx.amount.round())}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isIncome ? colors.accent : colors.secondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

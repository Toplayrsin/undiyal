import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';
import '../modals/loan_history_modal.dart';
import '../providers/app_state_provider.dart';

class LoansScreen extends ConsumerStatefulWidget {
  final VoidCallback onAddLoan;
  final void Function(Loan loan) onRecordPayment;

  const LoansScreen({
    super.key,
    required this.onAddLoan,
    required this.onRecordPayment,
  });

  @override
  ConsumerState<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends ConsumerState<LoansScreen> {
  String _activeFilter = 'all'; // 'all' | 'lent' | 'borrowed'

  void _showDeleteConfirm(Loan loan) {
    final colors = context.colors;
    final lang = ref.read(appStateProvider).language;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusLg)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppPalette.destructive.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(FeatherIcons.trash2, size: 16, color: AppPalette.destructive),
                ),
                const SizedBox(width: 10),
                Text(
                  AppTranslations.get('delete_loan_confirm_title', lang),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              AppTranslations.get('delete_loan_confirm_msg', lang, params: {'person': loan.person}),
              style: TextStyle(fontSize: 13, height: 1.5, color: colors.textMuted),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    AppTranslations.get('cancel_btn', lang),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textMuted),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    ref.read(appStateProvider.notifier).deleteLoan(loan.id);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.destructive,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusSm)),
                  ),
                  child: Text(
                    AppTranslations.get('delete_loan_btn', lang),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openHistoryModal(Loan loan) {
    final lang = ref.read(appStateProvider).language;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => LoanHistoryModal(
        loan: loan,
        language: lang,
        onRecordPayment: widget.onRecordPayment,
      ),
    );
  }

  String _formatFrequency(Loan loan, String lang) {
    switch (loan.frequency) {
      case LoanFrequency.daily:
        return AppTranslations.get('freq_daily', lang);
      case LoanFrequency.weekly:
        return AppTranslations.get('freq_weekly', lang);
      case LoanFrequency.monthly:
        return AppTranslations.get('freq_monthly', lang);
      case LoanFrequency.yearly:
        return AppTranslations.get('freq_yearly', lang);
      case LoanFrequency.customDays:
        return AppTranslations.get('freq_custom', lang, params: {'days': '${loan.customIntervalDays ?? 30}'});
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;

    final filteredLoans = state.loans.where((l) {
      if (_activeFilter == 'all') return true;
      if (_activeFilter == 'lent') return l.type == LoanType.lent;
      return l.type == LoanType.borrowed;
    }).toList();

    final lentTotal = state.loans
        .where((l) => l.type == LoanType.lent && !l.isSettled)
        .fold(0.0, (sum, l) => sum + l.remainingBalance);

    final borrowedTotal = state.loans
        .where((l) => l.type == LoanType.borrowed && !l.isSettled)
        .fold(0.0, (sum, l) => sum + l.remainingBalance);

    return Scaffold(
      backgroundColor: colors.background,
      body: ListView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 90),
        children: [
          // 1. Top Banner Stats: Money Lent & Money Borrowed
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(FeatherIcons.arrowUpRight, size: 12, color: colors.accent),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('money_lent_card', lang),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '+₹${CurrencyFormatter.formatNumber(lentTotal.round())}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.accent),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        AppTranslations.get('lent_to_family', lang),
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
                          Icon(FeatherIcons.arrowDownLeft, size: 12, color: colors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('money_borrowed_card', lang),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '-₹${CurrencyFormatter.formatNumber(borrowedTotal.round())}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.secondary),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        AppTranslations.get('borrowed_emis', lang),
                        style: TextStyle(fontSize: 10, color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Section Header with "+ Add Loan" Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppTranslations.get('loans_hub_title', lang),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslations.get('loans_hub_sub', lang),
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: widget.onAddLoan,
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
                        AppTranslations.get('add_loan_btn', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3. Filter Tabs (Horizontal Scrollable)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('all', AppTranslations.get('all_loans', lang, params: {'count': '${state.loans.length}'}), colors),
                const SizedBox(width: 6),
                _buildFilterChip('lent', AppTranslations.get('filter_lent', lang, params: {'count': '${state.loans.where((l) => l.type == LoanType.lent).length}'}), colors),
                const SizedBox(width: 6),
                _buildFilterChip('borrowed', AppTranslations.get('filter_borrowed', lang, params: {'count': '${state.loans.where((l) => l.type == LoanType.borrowed).length}'}), colors),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 4. Loans List
          if (filteredLoans.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: colors.borderSubtle, width: 1),
              ),
              child: Column(
                children: [
                  Icon(FeatherIcons.inbox, size: 24, color: colors.textMuted),
                  const SizedBox(height: 6),
                  Text(
                    AppTranslations.get('no_loans_found', lang),
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
              ),
            )
          else
            ...filteredLoans.map((loan) {
              final remaining = loan.remainingBalance;
              final progressPct = loan.totalAmount > 0
                  ? ((loan.paidAmount / loan.totalAmount) * 100).round().clamp(0, 100)
                  : 100;
              final badge = AppDateUtils.getLoanReminderBadge(loan.nextPayDate);
              final isLent = loan.type == LoanType.lent;

              final remainingInstallments = AppDateUtils.calculateRemainingInstallments(
                loan.totalAmount,
                loan.paidAmount,
                loan.installmentAmount,
              );
              final finishDate = AppDateUtils.estimateCompletionDate(
                loan.nextPayDate,
                loan.frequency,
                remainingInstallments,
                customIntervalDays: loan.customIntervalDays ?? 30,
              );
              final finishDateFormatted = AppDateUtils.formatMonthYear(finishDate);

              final badgeText = badge.isOverdue
                  ? AppTranslations.get('overdue_days', lang, params: {'days': '${badge.daysRemaining.abs()}'})
                  : badge.daysRemaining == 0
                      ? AppTranslations.get('due_today', lang)
                      : AppTranslations.get('due_in_days', lang, params: {'days': '${badge.daysRemaining}'});

              return InkWell(
                onTap: () => _openHistoryModal(loan),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(
                      color: badge.isOverdue || badge.isUrgent ? colors.urgentBorder : colors.border,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isLent ? colors.accentDim : colors.secondaryDim,
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                                  ),
                                  child: Text(
                                    isLent ? AppTranslations.get('money_lent_card', lang) : AppTranslations.get('money_borrowed_card', lang),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isLent ? colors.accent : colors.secondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '• ${_formatFrequency(loan, lang)}',
                                  style: TextStyle(fontSize: 10, color: colors.textMuted),
                                ),
                                if (loan.isInterestOnly) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                                      border: Border.all(color: colors.border, width: 0.5),
                                    ),
                                    child: Text(
                                      AppTranslations.get('interest_only_badge', lang),
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: badge.isOverdue ? colors.overdueBg : colors.urgentBg,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                              border: Border.all(color: colors.urgentBorder, width: 0.5),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: badge.isOverdue ? colors.overdueText : colors.urgentText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Person Name & Notes
                      Text(
                        loan.person,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.textPrimary),
                      ),
                      if (loan.notes != null && loan.notes!.isNotEmpty)
                        Text(
                          loan.notes!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: colors.textMuted),
                        ),
                      const SizedBox(height: 8),

                      // Next Due Date & Amount Row
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: colors.borderSubtle, width: 1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppTranslations.get('next_due_label', lang),
                                  style: TextStyle(fontSize: 10, color: colors.textMuted),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  AppDateUtils.formatFriendlyDate(loan.nextPayDate),
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textPrimary),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  loan.isInterestOnly && loan.installmentAmount != null
                                      ? AppTranslations.get('interest_due_label', lang)
                                      : loan.installmentAmount != null
                                          ? AppTranslations.get('installment_label', lang)
                                          : AppTranslations.get('pending_debt', lang),
                                  style: TextStyle(fontSize: 10, color: colors.textMuted),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  '₹${CurrencyFormatter.formatNumber(loan.installmentAmount != null ? loan.installmentAmount!.round() : remaining.round())}',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: colors.textPrimary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Progress Bar & Duration
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  loan.isInterestOnly
                                      ? '${AppTranslations.get('interest_paid_label', lang)}: ₹${CurrencyFormatter.formatNumber(loan.totalInterestPaid.round())}'
                                      : '${AppTranslations.get('installments_left', lang, params: {'count': '$remainingInstallments'})} • $progressPct% ${AppTranslations.get('settled_label', lang)}',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: colors.textSecondary),
                                ),
                                Text(
                                  loan.isInterestOnly
                                      ? '${AppTranslations.get('balance_due', lang)}: ₹${CurrencyFormatter.formatNumber(remaining.round())}'
                                      : finishDateFormatted != 'Settled'
                                          ? AppTranslations.get('debt_free_by', lang, params: {'date': finishDateFormatted})
                                          : AppTranslations.get('status_settled', lang),
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: colors.accent),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: (progressPct / 100).clamp(0.0, 1.0),
                                minHeight: 4,
                                backgroundColor: colors.surfaceSubtle,
                                valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Action Row: Record Installment Button & Trash Button
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => widget.onRecordPayment(loan),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                  border: Border.all(color: colors.border, width: 1),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(FeatherIcons.checkCircle, size: 13, color: colors.accent),
                                    const SizedBox(width: 6),
                                    Text(
                                      AppTranslations.get('record_installment_btn', lang),
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _showDeleteConfirm(loan),
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                border: Border.all(color: colors.border, width: 1),
                              ),
                              child: const Icon(FeatherIcons.trash2, size: 14, color: AppPalette.destructive),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onAddLoan,
        backgroundColor: colors.accent,
        foregroundColor: colors.isDark ? colors.background : Colors.white,
        child: const Icon(FeatherIcons.plus, size: 24),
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

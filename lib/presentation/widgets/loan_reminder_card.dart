import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class LoanReminderCard extends StatelessWidget {
  final List<Loan> urgentLoans;
  final String language;
  final void Function(Loan loan) onRecordPayment;
  final VoidCallback onViewAllLoans;

  const LoanReminderCard({
    super.key,
    required this.urgentLoans,
    required this.language,
    required this.onRecordPayment,
    required this.onViewAllLoans,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // Calm empty state when all loans are secure
    if (urgentLoans.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: colors.borderSubtle, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colors.accentDim,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(FeatherIcons.check, size: 14, color: colors.accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppTranslations.get('status_active', language)} • ${AppTranslations.get('app_subtitle', language)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppTranslations.get('safe_to_spend_desc', language),
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final priorityLoan = urgentLoans.first;
    final badgeInfo = AppDateUtils.getLoanReminderBadge(priorityLoan.nextPayDate);
    final remainingDebt = priorityLoan.remainingBalance;
    final isLent = priorityLoan.type == LoanType.lent;

    final remainingInstallments = AppDateUtils.calculateRemainingInstallments(
      priorityLoan.totalAmount,
      priorityLoan.paidAmount,
      priorityLoan.installmentAmount,
    );
    final estimatedFinishDateStr = AppDateUtils.estimateCompletionDate(
      priorityLoan.nextPayDate,
      priorityLoan.frequency,
      remainingInstallments,
      customIntervalDays: priorityLoan.customIntervalDays ?? 30,
    );
    final finishDateFormatted = AppDateUtils.formatMonthYear(estimatedFinishDateStr);
    final percentComplete = priorityLoan.totalAmount > 0
        ? ((priorityLoan.paidAmount / priorityLoan.totalAmount) * 100).round().clamp(0, 100)
        : 100;

    final badgeText = badgeInfo.isOverdue
        ? AppTranslations.get('overdue_days', language, params: {'days': '${badgeInfo.daysRemaining.abs()}'})
        : badgeInfo.daysRemaining == 0
            ? AppTranslations.get('due_today', language)
            : AppTranslations.get('due_in_days', language, params: {'days': '${badgeInfo.daysRemaining}'});

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Top Row
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(FeatherIcons.clock, size: 13, color: colors.accent),
                    const SizedBox(width: 6),
                    Text(
                      AppTranslations.get('urgent_loan_alert', language),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: onViewAllLoans,
                  child: Text(
                    AppTranslations.get('view_all_loans', language),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Loan Highlight Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: badgeInfo.isOverdue || badgeInfo.isUrgent ? colors.urgentBg : colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(
                color: badgeInfo.isOverdue || badgeInfo.isUrgent ? colors.urgentBorder : colors.border,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card Header: Person & Due Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            priorityLoan.person,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${isLent ? AppTranslations.get('money_lent_card', language) : AppTranslations.get('money_borrowed_card', language)} • ${_formatFrequency(priorityLoan, language)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeInfo.isOverdue ? colors.overdueBg : colors.urgentBg,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                        border: Border.all(color: colors.urgentBorder, width: 1),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: badgeInfo.isOverdue ? colors.overdueText : colors.urgentText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Due Date & Amount Row
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.borderSubtle, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppTranslations.get('next_due_label', language),
                            style: TextStyle(fontSize: 11, color: colors.textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppDateUtils.formatFriendlyDate(priorityLoan.nextPayDate),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            priorityLoan.installmentAmount != null
                                ? AppTranslations.get('installment_label', language)
                                : AppTranslations.get('pending_debt', language),
                            style: TextStyle(fontSize: 11, color: colors.textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '₹${CurrencyFormatter.formatNumber(priorityLoan.installmentAmount != null ? priorityLoan.installmentAmount!.round() : remainingDebt.round())}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Duration Progress Bar & Completion Meta
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppTranslations.get('installments_left', language, params: {'count': '$remainingInstallments'})} • $percentComplete% ${AppTranslations.get('settled_label', language)}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          Text(
                            finishDateFormatted != 'Settled'
                                ? AppTranslations.get('debt_free_by', language, params: {'date': finishDateFormatted})
                                : AppTranslations.get('status_settled', language),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: (percentComplete / 100).clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: colors.surfaceSubtle,
                          valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                // Action Button: Record Payment
                InkWell(
                  onTap: () => onRecordPayment(priorityLoan),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Container(
                    width: double.infinity,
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
                          AppTranslations.get('record_payment_btn', language),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
}

import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class LoanCard extends StatelessWidget {
  final Loan loan;
  final String language;
  final VoidCallback onRecordPayment;
  final VoidCallback? onDelete;

  const LoanCard({
    super.key,
    required this.loan,
    required this.language,
    required this.onRecordPayment,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBorrowed = loan.type == LoanType.borrowed;
    final daysRemaining = AppDateUtils.getDaysRemaining(loan.nextPayDate);
    final isDueToday = daysRemaining == 0;
    final isOverdue = daysRemaining < 0;

    String dueBadgeText;
    Color dueBadgeBg;
    Color dueBadgeTextCol;

    if (loan.isSettled) {
      dueBadgeText = 'SETTLED';
      dueBadgeBg = colors.badgeBg;
      dueBadgeTextCol = colors.badgeText;
    } else if (isDueToday) {
      dueBadgeText = AppTranslations.get('due_today', language);
      dueBadgeBg = colors.urgentBg;
      dueBadgeTextCol = colors.accent;
    } else if (isOverdue) {
      dueBadgeText = AppTranslations.get(
        'overdue_days',
        language,
        params: {'days': '${daysRemaining.abs()}'},
      );
      dueBadgeBg = colors.overdueBg;
      dueBadgeTextCol = AppPalette.destructive;
    } else {
      dueBadgeText = AppTranslations.get(
        'due_in_days',
        language,
        params: {'days': '$daysRemaining'},
      );
      dueBadgeBg = colors.badgeBg;
      dueBadgeTextCol = colors.badgeText;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: AppDimensions.cardPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: (isDueToday || isOverdue) && !loan.isSettled
              ? colors.accent.withOpacity(0.5)
              : colors.border,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: WHO & Due Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isBorrowed ? colors.cardExpense : colors.cardIncome,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                    child: Icon(
                      isBorrowed ? FeatherIcons.arrowDownLeft : FeatherIcons.arrowUpRight,
                      size: 16,
                      color: isBorrowed ? colors.accent : colors.highlight,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.person,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        isBorrowed ? 'Debt I Owe' : 'Money Lent Out',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: colors.textFaint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: dueBadgeBg,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  dueBadgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: dueBadgeTextCol,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Row 2: HOW MUCH (Remaining & Installment)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Balance Remaining',
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(loan.remainingBalance),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (loan.installmentAmount != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${loan.frequency.key} installment',
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(loan.installmentAmount!),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            child: LinearProgressIndicator(
              value: loan.progressRatio,
              minHeight: 5,
              backgroundColor: colors.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
            ),
          ),
          const SizedBox(height: 10),

          // Row 3: HOW LONG (Payments left & Payoff date)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppTranslations.get(
                  'installments_left',
                  language,
                  params: {'count': '${loan.installmentsRemaining}'},
                ),
                style: TextStyle(fontSize: 11, color: colors.textFaint),
              ),
              Text(
                AppTranslations.get(
                  'debt_free_by',
                  language,
                  params: {'date': AppDateUtils.formatDisplayDate(loan.estimatedPayoffDate)},
                ),
                style: TextStyle(fontSize: 11, color: colors.textFaint),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Action Button: 1-Tap Record Payment (Apple HIG min 44pt touch target)
          if (!loan.isSettled)
            SizedBox(
              width: double.infinity,
              height: AppDimensions.minTouchTarget,
              child: ElevatedButton.icon(
                onPressed: onRecordPayment,
                icon: const Icon(FeatherIcons.checkCircle, size: 16),
                label: Text(
                  AppTranslations.get('record_payment_btn', language),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: AppPalette.mistWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

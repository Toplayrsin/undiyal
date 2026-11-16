import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class LoanReminderBanner extends StatelessWidget {
  final List<Loan> loans;
  final String language;
  final void Function(Loan loan) onRecordPayment;

  const LoanReminderBanner({
    super.key,
    required this.loans,
    required this.language,
    required this.onRecordPayment,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // Find the most urgent borrowed loan due today or overdue
    Loan? urgentLoan;
    int minDays = 9999;

    for (final loan in loans) {
      if (loan.type == LoanType.borrowed && !loan.isSettled) {
        final days = AppDateUtils.getDaysRemaining(loan.nextPayDate);
        if (days <= 0 && days < minDays) {
          minDays = days;
          urgentLoan = loan;
        }
      }
    }

    if (urgentLoan == null) return const SizedBox.shrink();

    final isDueToday = minDays == 0;
    final badgeText = isDueToday
        ? AppTranslations.get('due_today', language)
        : AppTranslations.get('overdue_days', language, params: {'days': '${minDays.abs()}'});

    final installment = urgentLoan.installmentAmount != null
        ? CurrencyFormatter.format(urgentLoan.installmentAmount!)
        : CurrencyFormatter.format(urgentLoan.remainingBalance);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.urgentBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: colors.urgentBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.accent,
              shape: BoxShape.circle,
            ),
            child: const Icon(FeatherIcons.alertCircle, size: 18, color: AppPalette.mistWhite),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: colors.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: colors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        urgentLoan.person,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Installment: $installment',
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: () => onRecordPayment(urgentLoan!),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: AppPalette.mistWhite,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
              ),
              child: Text(
                AppTranslations.get('record_payment_btn', language),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

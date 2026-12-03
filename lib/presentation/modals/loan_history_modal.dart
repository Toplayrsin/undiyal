import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class LoanHistoryModal extends StatelessWidget {
  final Loan loan;
  final String language;
  final void Function(Loan loan) onRecordPayment;

  const LoanHistoryModal({
    super.key,
    required this.loan,
    required this.language,
    required this.onRecordPayment,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = language;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(FeatherIcons.clock, size: 17, color: colors.accent),
                  const SizedBox(width: 8),
                  Text(
                    AppTranslations.get('loan_history_title', lang),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.textPrimary),
                  ),
                ],
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: colors.surfaceSubtle, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Icon(FeatherIcons.x, size: 16, color: colors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Loan Person & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loan.person,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.textPrimary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: loan.isSettled ? colors.surfaceSubtle : colors.accentDim,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  border: Border.all(color: loan.isSettled ? colors.borderSubtle : colors.accent, width: 0.5),
                ),
                child: Text(
                  loan.isSettled ? AppTranslations.get('status_settled', lang) : AppTranslations.get('status_active', lang),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: loan.isSettled ? colors.textMuted : colors.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Summary Stats 3-Col Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: colors.borderSubtle, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(AppTranslations.get('total_principal', lang), style: TextStyle(fontSize: 10, color: colors.textMuted)),
                      const SizedBox(height: 2),
                      Text('₹${CurrencyFormatter.formatNumber(loan.totalAmount.round())}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.textPrimary)),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: colors.borderSubtle),
                Expanded(
                  child: Column(
                    children: [
                      Text(AppTranslations.get('total_paid', lang), style: TextStyle(fontSize: 10, color: colors.textMuted)),
                      const SizedBox(height: 2),
                      Text('₹${CurrencyFormatter.formatNumber(loan.paidAmount.round())}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.accent)),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: colors.borderSubtle),
                Expanded(
                  child: Column(
                    children: [
                      Text(AppTranslations.get('balance_due', lang), style: TextStyle(fontSize: 10, color: colors.textMuted)),
                      const SizedBox(height: 2),
                      Text('₹${CurrencyFormatter.formatNumber(loan.remainingBalance.round())}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.secondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (loan.paidBeforeApp > 0 || loan.isInterestOnly) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  if (loan.paidBeforeApp > 0)
                    Text(
                      '${AppTranslations.get('paid_before_app_short', lang)}: ₹${CurrencyFormatter.formatNumber(loan.paidBeforeApp.round())}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary),
                    ),
                  if (loan.isInterestOnly)
                    Text(
                      '${AppTranslations.get('interest_paid_label', lang)}: ₹${CurrencyFormatter.formatNumber(loan.totalInterestPaid.round())}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.secondary),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),

          // Record Installment CTA if active
          if (!loan.isSettled) ...[
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                onRecordPayment(loan);
              },
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FeatherIcons.checkCircle, size: 14, color: colors.isDark ? colors.background : Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      AppTranslations.get('record_installment_btn', lang),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.isDark ? colors.background : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Payment History Header
          Text(
            AppTranslations.get('payment_history_label', lang),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textSecondary),
          ),
          const SizedBox(height: 6),

          // Payment List
          Expanded(
            child: loan.payments.isEmpty
                ? Center(
                    child: Text(
                      AppTranslations.get('no_payments_yet', lang),
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  )
                : ListView.builder(
                    itemCount: loan.payments.length,
                    itemBuilder: (ctx, idx) {
                      final p = loan.payments[idx];
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: colors.borderSubtle, width: 1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppDateUtils.formatFriendlyDate(p.date),
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.textPrimary),
                                    ),
                                    if (p.isInterest) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: colors.secondaryDim,
                                          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                                        ),
                                        child: Text(
                                          AppTranslations.get('interest_payment_option', lang),
                                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: colors.secondary),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (p.note != null && p.note!.isNotEmpty)
                                  Text(p.note!, style: TextStyle(fontSize: 11, color: colors.textMuted)),
                              ],
                            ),
                            Text(
                              '+₹${CurrencyFormatter.formatNumber(p.amount.round())}',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.accent),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

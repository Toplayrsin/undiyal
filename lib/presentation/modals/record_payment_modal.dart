import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class RecordPaymentModal extends StatefulWidget {
  final Loan loan;
  final String language;
  final void Function(double amount, String date, String? note, bool isPrincipalPayment) onRecord;

  const RecordPaymentModal({
    super.key,
    required this.loan,
    required this.language,
    required this.onRecord,
  });

  @override
  State<RecordPaymentModal> createState() => _RecordPaymentModalState();
}

class _RecordPaymentModalState extends State<RecordPaymentModal> {
  late final TextEditingController _amountController;
  final TextEditingController _noteController = TextEditingController();
  late String _date;
  late bool _isPrincipalPayment;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isPrincipalPayment = !widget.loan.isInterestOnly;
    final defaultAmount = widget.loan.installmentAmount ?? widget.loan.remainingBalance;
    _amountController = TextEditingController(text: defaultAmount.toStringAsFixed(0));
    _date = AppDateUtils.getTodayDateString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Please enter a valid amount');
      return;
    }
    widget.onRecord(
      amount,
      _date,
      _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      _isPrincipalPayment,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;
    final isLent = widget.loan.type == LoanType.lent;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isLent
                    ? AppTranslations.get('modal_record_received', lang)
                    : AppTranslations.get('modal_record_repaid', lang),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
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
          const SizedBox(height: 4),
          Text(
            '${widget.loan.person} • ${AppTranslations.get('balance_due', lang)}: ₹${CurrencyFormatter.formatNumber(widget.loan.remainingBalance.round())}',
            style: TextStyle(fontSize: 12, color: colors.textMuted),
          ),
          const SizedBox(height: 14),

          if (widget.loan.isInterestOnly) ...[
            Text(
              AppTranslations.get('payment_applies_to_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isPrincipalPayment = false;
                        final interestAmt = widget.loan.installmentAmount ?? 0;
                        if (interestAmt > 0) {
                          _amountController.text = interestAmt.toStringAsFixed(0);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: !_isPrincipalPayment ? colors.secondaryDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(
                          color: !_isPrincipalPayment ? colors.secondary : colors.border,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('interest_payment_option', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: !_isPrincipalPayment ? colors.secondary : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isPrincipalPayment = true;
                        _amountController.text = widget.loan.remainingBalance.toStringAsFixed(0);
                      });
                    },
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _isPrincipalPayment ? colors.accentDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(
                          color: _isPrincipalPayment ? colors.accent : colors.border,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('principal_payment_option', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _isPrincipalPayment ? colors.accent : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Amount Input
          Text(
            AppTranslations.get('repay_amount_label', lang),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary),
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              border: Border.all(color: _error != null ? AppPalette.destructive : colors.border, width: 1),
            ),
            child: TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.textPrimary),
              decoration: InputDecoration(
                border: InputBorder.none,
                prefixText: '₹ ',
                hintText: AppTranslations.get('repay_amount_placeholder', lang),
                hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 4),
            Text(_error!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppPalette.destructive)),
          ],
          const SizedBox(height: 12),

          // Note Input
          Text(
            AppTranslations.get('repay_note_label', lang),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary),
          ),
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: TextField(
              controller: _noteController,
              style: TextStyle(fontSize: 13, color: colors.textPrimary),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: AppTranslations.get('repay_note_placeholder', lang),
                hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Repay Advance Notice
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
            child: Text(
              AppTranslations.get('repay_advance_info', lang, params: {'freq': widget.loan.frequency.key}),
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
          ),
          const SizedBox(height: 18),

          // Buttons Row: Cancel & Confirm
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  AppTranslations.get('cancel_btn', lang),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textMuted),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _handleConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.isDark ? colors.background : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                ),
                child: Text(
                  AppTranslations.get('confirm_advance_btn', lang),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

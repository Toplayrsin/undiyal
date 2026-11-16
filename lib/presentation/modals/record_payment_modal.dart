import 'package:flutter/material.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class RecordPaymentModal extends StatefulWidget {
  final Loan loan;
  final String language;
  final void Function(double amount, String date, String? note) onRecord;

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

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;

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
                'Record Payment: ${widget.loan.person}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Remaining balance: ${CurrencyFormatter.format(widget.loan.remainingBalance)}',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Amount Input
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: colors.textPrimary),
            decoration: InputDecoration(
              labelText: AppTranslations.get('amount', lang),
              prefixText: '₹ ',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
            ),
          ),
          const SizedBox(height: 14),

          // Note Input
          TextField(
            controller: _noteController,
            style: TextStyle(fontSize: 14, color: colors.textPrimary),
            decoration: InputDecoration(
              labelText: AppTranslations.get('notes', lang),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
            ),
          ),
          const SizedBox(height: 20),

          // Confirm CTA
          SizedBox(
            width: double.infinity,
            height: AppDimensions.minTouchTarget,
            child: ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
                if (amount <= 0) return;
                widget.onRecord(amount, _date, _noteController.text.trim().isEmpty ? null : _noteController.text.trim());
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: AppPalette.mistWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
              ),
              child: Text(
                AppTranslations.get('record_payment_btn', lang),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

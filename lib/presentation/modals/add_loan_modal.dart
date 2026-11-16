import 'package:flutter/material.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';

class AddLoanModal extends StatefulWidget {
  final String language;
  final void Function(Loan loan) onAddLoan;

  const AddLoanModal({
    super.key,
    required this.language,
    required this.onAddLoan,
  });

  @override
  State<AddLoanModal> createState() => _AddLoanModalState();
}

class _AddLoanModalState extends State<AddLoanModal> {
  LoanType _type = LoanType.borrowed;
  final TextEditingController _personController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _installmentController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  LoanFrequency _frequency = LoanFrequency.monthly;
  late String _startDate;
  late String _nextPayDate;

  @override
  void initState() {
    super.initState();
    _startDate = AppDateUtils.getTodayDateString();
    _nextPayDate = AppDateUtils.computeNextPayDate(_startDate, _frequency);
  }

  @override
  void dispose() {
    _personController.dispose();
    _totalAmountController.dispose();
    _installmentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;

    return SingleChildScrollView(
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
                AppTranslations.get('add_loan_btn', lang),
                style: TextStyle(
                  fontSize: 18,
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
          const SizedBox(height: 16),

          // Loan Type Selector (Borrowed vs. Lent)
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppTranslations.get('borrowed_tab', lang))),
                  selected: _type == LoanType.borrowed,
                  selectedColor: colors.accent,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _type == LoanType.borrowed ? AppPalette.mistWhite : colors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _type = LoanType.borrowed),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppTranslations.get('lent_tab', lang))),
                  selected: _type == LoanType.lent,
                  selectedColor: colors.accent,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _type == LoanType.lent ? AppPalette.mistWhite : colors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _type = LoanType.lent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Person Name
          TextField(
            controller: _personController,
            style: TextStyle(fontSize: 14, color: colors.textPrimary),
            decoration: InputDecoration(
              labelText: AppTranslations.get('person_name', lang),
              hintText: 'e.g. Brother, Bike EMI, Shopkeeper',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
            ),
          ),
          const SizedBox(height: 14),

          // Total Amount & Installment
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _totalAmountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Total Amount (₹)',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _installmentController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Per Due Date (₹)',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Frequency Dropdown
          DropdownButtonFormField<LoanFrequency>(
            value: _frequency,
            decoration: InputDecoration(
              labelText: AppTranslations.get('frequency', lang),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
            ),
            dropdownColor: colors.surface,
            items: const [
              DropdownMenuItem(value: LoanFrequency.daily, child: Text('Daily')),
              DropdownMenuItem(value: LoanFrequency.weekly, child: Text('Weekly')),
              DropdownMenuItem(value: LoanFrequency.monthly, child: Text('Monthly')),
              DropdownMenuItem(value: LoanFrequency.yearly, child: Text('Yearly')),
            ],
            onChanged: (freq) {
              if (freq != null) {
                setState(() {
                  _frequency = freq;
                  _nextPayDate = AppDateUtils.computeNextPayDate(_startDate, freq);
                });
              }
            },
          ),
          const SizedBox(height: 14),

          // Next Due Date Info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppTranslations.get('next_due_label', lang),
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
                Text(
                  AppDateUtils.formatDisplayDate(_nextPayDate),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colors.accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Submit CTA
          SizedBox(
            width: double.infinity,
            height: AppDimensions.minTouchTarget,
            child: ElevatedButton(
              onPressed: () {
                final person = _personController.text.trim();
                final total = double.tryParse(_totalAmountController.text.trim()) ?? 0.0;
                final installment = double.tryParse(_installmentController.text.trim());

                if (person.isEmpty || total <= 0) return;

                final loan = Loan(
                  id: 'loan_${DateTime.now().millisecondsSinceEpoch}',
                  type: _type,
                  person: person,
                  totalAmount: total,
                  paidAmount: 0.0,
                  frequency: _frequency,
                  startDate: _startDate,
                  nextPayDate: _nextPayDate,
                  installmentAmount: installment,
                  notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
                );

                widget.onAddLoan(loan);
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
                AppTranslations.get('save', lang),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

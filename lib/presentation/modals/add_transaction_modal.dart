import 'package:flutter/material.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';

class AddTransactionModal extends StatefulWidget {
  final String language;
  final void Function(Transaction tx) onAddTransaction;

  const AddTransactionModal({
    super.key,
    required this.language,
    required this.onAddTransaction,
  });

  @override
  State<AddTransactionModal> createState() => _AddTransactionModalState();
}

class _AddTransactionModalState extends State<AddTransactionModal> {
  TransactionType _type = TransactionType.expense;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController(text: 'General');
  late String _date;

  @override
  void initState() {
    super.initState();
    _date = AppDateUtils.getTodayDateString();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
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
                AppTranslations.get('add_entry_btn', lang),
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
          const SizedBox(height: 14),

          // Type Chips (Income vs Expense)
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppTranslations.get('filter_expenses', lang))),
                  selected: _type == TransactionType.expense,
                  selectedColor: colors.secondary,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _type == TransactionType.expense ? AppPalette.mistWhite : colors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _type = TransactionType.expense),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppTranslations.get('filter_income', lang))),
                  selected: _type == TransactionType.income,
                  selectedColor: colors.accent,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _type == TransactionType.income ? AppPalette.mistWhite : colors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _type = TransactionType.income),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Title
          TextField(
            controller: _titleController,
            style: TextStyle(fontSize: 14, color: colors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Description / Title',
              hintText: 'e.g. Vegetables, Daily Wage, Tea',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
            ),
          ),
          const SizedBox(height: 14),

          // Amount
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
          const SizedBox(height: 20),

          // Save CTA
          SizedBox(
            width: double.infinity,
            height: AppDimensions.minTouchTarget,
            child: ElevatedButton(
              onPressed: () {
                final title = _titleController.text.trim();
                final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
                if (title.isEmpty || amount <= 0) return;

                final tx = Transaction(
                  id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
                  type: _type,
                  categoryId: 'general',
                  categoryName: _categoryController.text.trim(),
                  categoryIcon: _type == TransactionType.income ? 'arrow-down-left' : 'arrow-up-right',
                  title: title,
                  amount: amount,
                  date: _date,
                );

                widget.onAddTransaction(tx);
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

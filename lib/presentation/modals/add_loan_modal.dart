import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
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
  final TextEditingController _paidBeforeController = TextEditingController();
  final TextEditingController _installmentController = TextEditingController();
  final TextEditingController _customDaysController = TextEditingController(text: '15');
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  LoanFrequency _frequency = LoanFrequency.monthly;
  bool _isInterestOnly = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _dateController.text = AppDateUtils.computeNextPayDate(
      AppDateUtils.getTodayDateString(),
      LoanFrequency.monthly,
    );
  }

  @override
  void dispose() {
    _personController.dispose();
    _totalAmountController.dispose();
    _paidBeforeController.dispose();
    _installmentController.dispose();
    _customDaysController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleQuickDate(int daysAhead) {
    setState(() {
      _dateController.text = AppDateUtils.computeNextPayDate(
        AppDateUtils.getTodayDateString(),
        LoanFrequency.customDays,
        customIntervalDays: daysAhead,
      );
    });
  }

  void _handleSave() {
    final person = _personController.text.trim();
    final total = double.tryParse(_totalAmountController.text.trim());
    final paidBefore = double.tryParse(_paidBeforeController.text.trim()) ?? 0.0;
    final installment = double.tryParse(_installmentController.text.trim());
    final customDays = int.tryParse(_customDaysController.text.trim()) ?? 15;
    final nextDate = _dateController.text.trim();

    if (person.isEmpty) {
      setState(() => _error = 'Please enter a person name or purpose');
      return;
    }
    if (total == null || total <= 0) {
      setState(() => _error = 'Please enter a valid total amount');
      return;
    }
    if (paidBefore < 0 || paidBefore > total) {
      setState(() => _error = 'Already paid amount must be between ₹0 and total amount');
      return;
    }

    final loan = Loan(
      id: 'loan-${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      person: person,
      totalAmount: total,
      paidAmount: paidBefore,
      paidBeforeApp: paidBefore,
      isInterestOnly: _isInterestOnly,
      frequency: _frequency,
      customIntervalDays: _frequency == LoanFrequency.customDays ? customDays : null,
      nextPayDate: nextDate.isNotEmpty ? nextDate : AppDateUtils.getTodayDateString(),
      startDate: AppDateUtils.getTodayDateString(),
      installmentAmount: installment,
      reminderEnabled: true,
      status: paidBefore >= total ? 'settled' : 'active',
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    widget.onAddLoan(loan);
    Navigator.of(context).pop();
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
      child: SingleChildScrollView(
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
                      AppTranslations.get('modal_add_loan_title', lang),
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
            const SizedBox(height: 14),

            // Type Switcher
            Text(
              AppTranslations.get('modal_loan_type', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _type = LoanType.borrowed),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _type == LoanType.borrowed ? colors.secondaryDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: _type == LoanType.borrowed ? colors.secondary : colors.border, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('loan_type_borrowed_sub', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _type == LoanType.borrowed ? colors.textPrimary : colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _type = LoanType.lent),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _type == LoanType.lent ? colors.accentDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: _type == LoanType.lent ? colors.accent : colors.border, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('loan_type_lent_sub', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _type == LoanType.lent ? colors.textPrimary : colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Person / Purpose
            Text(
              AppTranslations.get('person_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: colors.border, width: 1),
              ),
              child: TextField(
                controller: _personController,
                style: TextStyle(fontSize: 13, color: colors.textPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: AppTranslations.get('person_placeholder', lang),
                  hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            const SizedBox(height: 12),

            // Amounts Row: Total & Installment
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppTranslations.get('total_amount_label', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: TextField(
                          controller: _totalAmountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: TextStyle(fontSize: 13, color: colors.textPrimary),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            prefixText: '₹ ',
                            hintText: AppTranslations.get('amount_placeholder', lang),
                            hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          onChanged: (_) => setState(() => _error = null),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isInterestOnly
                            ? AppTranslations.get('interest_amount_label', lang)
                            : AppTranslations.get('installment_amount_label', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: TextField(
                          controller: _installmentController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: TextStyle(fontSize: 13, color: colors.textPrimary),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            prefixText: '₹ ',
                            hintText: AppTranslations.get('installment_placeholder', lang),
                            hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Repayment Mode (Principal + EMI vs Interest Only)
            Text(
              AppTranslations.get('repayment_mode_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isInterestOnly = false),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                      decoration: BoxDecoration(
                        color: !_isInterestOnly ? colors.accentDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: !_isInterestOnly ? colors.accent : colors.border, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('mode_principal_emi', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: !_isInterestOnly ? colors.accent : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isInterestOnly = true),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                      decoration: BoxDecoration(
                        color: _isInterestOnly ? colors.secondaryDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: _isInterestOnly ? colors.secondary : colors.border, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('mode_interest_only', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _isInterestOnly ? colors.secondary : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isInterestOnly) ...[
              const SizedBox(height: 4),
              Text(
                AppTranslations.get('interest_only_hint', lang),
                style: TextStyle(fontSize: 11, color: colors.textMuted),
              ),
            ],
            const SizedBox(height: 12),

            // Already Paid Before App (Optional)
            Text(
              AppTranslations.get('paid_before_app_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: colors.border, width: 1),
              ),
              child: TextField(
                controller: _paidBeforeController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(fontSize: 13, color: colors.textPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  prefixText: '₹ ',
                  hintText: AppTranslations.get('paid_before_app_placeholder', lang),
                  hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            const SizedBox(height: 12),

            // Frequency Chips
            Text(
              AppTranslations.get('frequency_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildFreqChip(LoanFrequency.daily, AppTranslations.get('freq_daily', lang), colors),
                _buildFreqChip(LoanFrequency.weekly, AppTranslations.get('freq_weekly', lang), colors),
                _buildFreqChip(LoanFrequency.monthly, AppTranslations.get('freq_monthly', lang), colors),
                _buildFreqChip(LoanFrequency.yearly, AppTranslations.get('freq_yearly', lang), colors),
                _buildFreqChip(LoanFrequency.customDays, AppTranslations.get('custom_days_label', lang), colors),
              ],
            ),

            if (_frequency == LoanFrequency.customDays) ...[
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  border: Border.all(color: colors.border, width: 1),
                ),
                child: TextField(
                  controller: _customDaysController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 13, color: colors.textPrimary),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: AppTranslations.get('custom_days_placeholder', lang),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Next Due Date & Quick Date Buttons
            Text(
              AppTranslations.get('next_due_date_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: colors.border, width: 1),
              ),
              child: TextField(
                controller: _dateController,
                style: TextStyle(fontSize: 13, color: colors.textPrimary),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'YYYY-MM-DD',
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Quick Date Buttons
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _handleQuickDate(1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: colors.borderSubtle, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('quick_tomorrow', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: InkWell(
                    onTap: () => _handleQuickDate(7),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: colors.borderSubtle, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('quick_1week', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: InkWell(
                    onTap: () => _handleQuickDate(30),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: colors.borderSubtle, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        AppTranslations.get('quick_1month', lang),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Notes
            Text(
              AppTranslations.get('notes_label', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: colors.border, width: 1),
              ),
              child: TextField(
                controller: _notesController,
                style: TextStyle(fontSize: 13, color: colors.textPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: AppTranslations.get('notes_placeholder', lang),
                  hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppPalette.destructive)),
            ],
            const SizedBox(height: 18),

            // Save CTA
            InkWell(
              onTap: _handleSave,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FeatherIcons.check, size: 15, color: colors.isDark ? colors.background : Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      AppTranslations.get('save_loan_btn', lang),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: colors.isDark ? colors.background : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFreqChip(LoanFrequency freq, String label, UntiyalThemeColors colors) {
    final isSelected = _frequency == freq;
    return InkWell(
      onTap: () {
        setState(() {
          _frequency = freq;
          _dateController.text = AppDateUtils.computeNextPayDate(
            AppDateUtils.getTodayDateString(),
            freq,
          );
        });
      },
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.accentDim : colors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(color: isSelected ? colors.accent : colors.border, width: 1),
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

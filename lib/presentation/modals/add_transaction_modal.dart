import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';

class AddTransactionModal extends StatefulWidget {
  final String language;
  final TransactionType initialType;
  final String initialCategoryName;
  final List<CategoryItem> incomeCategories;
  final List<CategoryItem> expenseCategories;
  final void Function(Transaction tx) onAddTransaction;

  const AddTransactionModal({
    super.key,
    required this.language,
    this.initialType = TransactionType.income,
    this.initialCategoryName = '',
    required this.incomeCategories,
    required this.expenseCategories,
    required this.onAddTransaction,
  });

  @override
  State<AddTransactionModal> createState() => _AddTransactionModalState();
}

class _AddTransactionModalState extends State<AddTransactionModal> {
  late TransactionType _txType;
  CategoryItem? _selectedCat;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _amountError;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _txType = widget.initialType;
    _initDefaultCategory();
  }

  void _initDefaultCategory() {
    final catList = _txType == TransactionType.income ? widget.incomeCategories : widget.expenseCategories;
    CategoryItem? matched;
    if (widget.initialCategoryName.isNotEmpty) {
      for (final c in catList) {
        if (c.name.toLowerCase().contains(widget.initialCategoryName.toLowerCase())) {
          matched = c;
          break;
        }
      }
    }
    _selectedCat = matched ?? (catList.isNotEmpty ? catList.first : null);
    if (_selectedCat != null) {
      _titleController.text = _selectedCat!.name;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleSelectType(TransactionType newType) {
    setState(() {
      _txType = newType;
      _amountError = null;
      _titleError = null;
      final list = newType == TransactionType.income ? widget.incomeCategories : widget.expenseCategories;
      _selectedCat = list.isNotEmpty ? list.first : null;
      if (_selectedCat != null) {
        _titleController.text = _selectedCat!.name;
      }
    });
  }

  void _handleSelectCategory(CategoryItem cat) {
    setState(() {
      _selectedCat = cat;
      _titleController.text = cat.name;
      _titleError = null;
    });
  }

  void _handleAddPreset(double val) {
    final current = double.tryParse(_amountController.text.trim()) ?? 0.0;
    setState(() {
      _amountController.text = (current + val).toStringAsFixed(0);
      _amountError = null;
    });
  }

  void _handleSave() {
    final parsedAmount = double.tryParse(_amountController.text.trim());
    final title = _titleController.text.trim();

    bool hasError = false;

    if (parsedAmount == null || parsedAmount <= 0) {
      setState(() {
        _amountError = AppTranslations.get('amount_error_msg', widget.language);
      });
      hasError = true;
    }

    if (title.isEmpty) {
      setState(() {
        _titleError = AppTranslations.get('title_error_msg', widget.language);
      });
      hasError = true;
    }

    if (hasError) return;

    final catId = _selectedCat?.id ?? 'cat-custom';
    final catName = _selectedCat?.name ?? (title.isNotEmpty ? title : 'General');
    final catIcon = _selectedCat?.icon ?? 'tag';

    final tx = Transaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      type: _txType,
      categoryId: catId,
      categoryName: catName,
      categoryIcon: catIcon,
      title: title,
      amount: parsedAmount!,
      date: AppDateUtils.getTodayDateString(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    widget.onAddTransaction(tx);
    Navigator.of(context).pop();
  }

  IconData _resolveCategoryIcon(String iconName) {
    switch (iconName) {
      case 'briefcase':
        return FeatherIcons.briefcase;
      case 'trending-up':
        return FeatherIcons.trendingUp;
      case 'shopping-bag':
        return FeatherIcons.shoppingBag;
      case 'credit-card':
        return FeatherIcons.creditCard;
      case 'plus-circle':
        return FeatherIcons.plusCircle;
      case 'shopping-cart':
        return FeatherIcons.shoppingCart;
      case 'home':
        return FeatherIcons.home;
      case 'users':
        return FeatherIcons.users;
      case 'compass':
        return FeatherIcons.compass;
      case 'zap':
        return FeatherIcons.zap;
      case 'activity':
        return FeatherIcons.activity;
      case 'user':
        return FeatherIcons.user;
      case 'coffee':
        return FeatherIcons.coffee;
      default:
        return FeatherIcons.tag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;
    final activeCategories = _txType == TransactionType.income ? widget.incomeCategories : widget.expenseCategories;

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
            // Header Row: Plus Icon, Title & Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(FeatherIcons.plusCircle, size: 17, color: colors.accent),
                    const SizedBox(width: 6),
                    Text(
                      AppTranslations.get('modal_add_tx_title', lang),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(FeatherIcons.x, size: 16, color: colors.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Type Switcher: Income | Expense
            Text(
              AppTranslations.get('modal_tx_type', lang),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _handleSelectType(TransactionType.income),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _txType == TransactionType.income ? colors.accentDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(
                          color: _txType == TransactionType.income ? colors.accent : colors.border,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FeatherIcons.arrowDownLeft,
                            size: 12,
                            color: _txType == TransactionType.income ? colors.accent : colors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('tx_income', lang),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _txType == TransactionType.income ? colors.textPrimary : colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => _handleSelectType(TransactionType.expense),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _txType == TransactionType.expense ? colors.secondaryDim : colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(
                          color: _txType == TransactionType.expense ? colors.secondary : colors.border,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            FeatherIcons.arrowUpRight,
                            size: 12,
                            color: _txType == TransactionType.expense ? colors.secondary : colors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('tx_expense', lang),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _txType == TransactionType.expense ? colors.textPrimary : colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Dynamic Category List
            Text(
              AppTranslations.get('category_label', lang),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: activeCategories.map((cat) {
                final isSelected = _selectedCat?.id == cat.id;
                return InkWell(
                  onTap: () => _handleSelectCategory(cat),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? colors.accentDim : colors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      border: Border.all(
                        color: isSelected ? colors.accent : colors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _resolveCategoryIcon(cat.icon),
                          size: 11,
                          color: isSelected ? colors.accent : colors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? colors.textPrimary : colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Amount Field with In-line Error Throwing
            Text(
              AppTranslations.get('amount_label', lang),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(
                  color: _amountError != null ? AppPalette.destructive : colors.border,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    '₹',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: _amountError != null ? AppPalette.destructive : colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      autofocus: true,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: '0',
                        hintStyle: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: colors.textMuted,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      ),
                      onChanged: (val) {
                        if (_amountError != null) setState(() => _amountError = null);
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Explicit Amount Error Feedback
            if (_amountError != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(FeatherIcons.alertCircle, size: 12, color: AppPalette.destructive),
                  const SizedBox(width: 4),
                  Text(
                    _amountError!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.destructive,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),

            // Quick Add Presets (+100, +200, +500, +1000)
            Row(
              children: [100.0, 200.0, 500.0, 1000.0].map((preset) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () => _handleAddPreset(preset),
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
                          '+₹${preset.toInt()}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: colors.accent,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Title / Description Field with In-line Validation Alert
            Text(
              AppTranslations.get('title_label', lang),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(
                  color: _titleError != null ? AppPalette.destructive : colors.border,
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _titleController,
                style: TextStyle(fontSize: 13, color: colors.textPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'e.g. Monthly salary, Grocery run, Rent',
                  hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                onChanged: (val) {
                  if (_titleError != null) setState(() => _titleError = null);
                },
              ),
            ),

            // Explicit Title Error Feedback (Alert requested by user)
            if (_titleError != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(FeatherIcons.alertCircle, size: 12, color: AppPalette.destructive),
                  const SizedBox(width: 4),
                  Text(
                    _titleError!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.destructive,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),

            // Notes (Optional)
            Text(
              AppTranslations.get('notes_optional', lang),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
                letterSpacing: 0.5,
              ),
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
                  hintText: 'e.g. Paid via UPI, Cash handover',
                  hintStyle: TextStyle(fontSize: 13, color: colors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Save Button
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
                    Icon(
                      FeatherIcons.check,
                      size: 15,
                      color: colors.isDark ? colors.background : Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppTranslations.get('save_transaction_btn', lang),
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
}

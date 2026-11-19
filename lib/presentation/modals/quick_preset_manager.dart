import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/quick_preset.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';

final List<Map<String, dynamic>> kPresetIcons = [
  {'name': 'coffee', 'icon': FeatherIcons.coffee},
  {'name': 'shopping-cart', 'icon': FeatherIcons.shoppingCart},
  {'name': 'compass', 'icon': FeatherIcons.compass},
  {'name': 'briefcase', 'icon': FeatherIcons.briefcase},
  {'name': 'zap', 'icon': FeatherIcons.zap},
  {'name': 'smartphone', 'icon': FeatherIcons.smartphone},
  {'name': 'shield', 'icon': FeatherIcons.shield},
  {'name': 'hard-drive', 'icon': FeatherIcons.hardDrive},
  {'name': 'tag', 'icon': FeatherIcons.tag},
  {'name': 'home', 'icon': FeatherIcons.home},
  {'name': 'gift', 'icon': FeatherIcons.gift},
  {'name': 'tool', 'icon': FeatherIcons.settings},
  {'name': 'phone', 'icon': FeatherIcons.phone},
  {'name': 'wifi', 'icon': FeatherIcons.wifi},
  {'name': 'users', 'icon': FeatherIcons.users},
];

IconData getPresetIcon(String iconName) {
  for (final item in kPresetIcons) {
    if (item['name'] == iconName) return item['icon'] as IconData;
  }
  return FeatherIcons.coffee;
}

class QuickPresetManager extends StatefulWidget {
  final List<QuickLogPreset> presets;
  final List<CategoryItem> incomeCategories;
  final List<CategoryItem> expenseCategories;
  final String language;
  final void Function(QuickLogPreset preset) onAddPreset;
  final void Function(String id) onDeletePreset;

  const QuickPresetManager({
    super.key,
    required this.presets,
    required this.incomeCategories,
    required this.expenseCategories,
    required this.language,
    required this.onAddPreset,
    required this.onDeletePreset,
  });

  @override
  State<QuickPresetManager> createState() => _QuickPresetManagerState();
}

class _QuickPresetManagerState extends State<QuickPresetManager> {
  TransactionType _type = TransactionType.expense;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _selectedIcon = 'coffee';
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _handleAdd() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());

    if (title.isEmpty) {
      setState(() => _error = 'Please enter a title');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Please enter a valid amount');
      return;
    }

    final catList = _type == TransactionType.income ? widget.incomeCategories : widget.expenseCategories;
    final defaultCat = catList.isNotEmpty ? catList.first : null;

    widget.onAddPreset(QuickLogPreset(
      id: 'preset-${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      title: title,
      amount: amount,
      icon: _selectedIcon,
      categoryId: defaultCat?.id ?? (_type == TransactionType.income ? 'cat-inc-salary' : 'cat-exp-other'),
      categoryName: defaultCat?.name ?? (_type == TransactionType.income ? 'Income' : 'Personal Spending'),
    ));

    _titleController.clear();
    _amountController.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: colors.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.get('section_quick_log_presets', lang),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            AppTranslations.get('quick_presets_sub', lang),
            style: TextStyle(fontSize: 11, color: colors.textMuted),
          ),
          const SizedBox(height: 10),

          // Existing Presets List
          ...widget.presets.map((preset) {
            final isIncome = preset.type == TransactionType.income;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: colors.border, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      getPresetIcon(preset.icon),
                      size: 14,
                      color: isIncome ? colors.accent : colors.secondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                preset.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textPrimary),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: isIncome ? colors.accentDim : colors.secondaryDim,
                                borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                                border: Border.all(color: colors.borderSubtle, width: 0.5),
                              ),
                              child: Text(
                                isIncome ? '+ INC' : '- EXP',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: isIncome ? colors.accent : colors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '₹${CurrencyFormatter.formatNumber(preset.amount.round())}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => widget.onDeletePreset(preset.id),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      child: const Icon(FeatherIcons.trash2, size: 14, color: AppPalette.destructive),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),

          // Add New Preset Form
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderSubtle, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+ ${AppTranslations.get('add_preset_btn', lang).toUpperCase()}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),

                // Type toggle (Expense vs Income)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _type = TransactionType.expense),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _type == TransactionType.expense ? colors.secondaryDim : colors.surfaceElevated,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                            border: Border.all(
                              color: _type == TransactionType.expense ? colors.secondary : colors.border,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppTranslations.get('preset_type_expense', lang),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _type == TransactionType.expense ? colors.textPrimary : colors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _type = TransactionType.income),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _type == TransactionType.income ? colors.accentDim : colors.surfaceElevated,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                            border: Border.all(
                              color: _type == TransactionType.income ? colors.accent : colors.border,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppTranslations.get('preset_type_income', lang),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _type == TransactionType.income ? colors.textPrimary : colors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Inputs
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: TextField(
                          controller: _titleController,
                          style: TextStyle(fontSize: 12, color: colors.textPrimary),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: AppTranslations.get('preset_title_placeholder', lang),
                            hintStyle: TextStyle(fontSize: 12, color: colors.textMuted),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onChanged: (_) => setState(() => _error = null),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: TextStyle(fontSize: 12, color: colors.textPrimary),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: AppTranslations.get('preset_amount_placeholder', lang),
                            hintStyle: TextStyle(fontSize: 12, color: colors.textMuted),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onChanged: (_) => setState(() => _error = null),
                        ),
                      ),
                    ),
                  ],
                ),

                if (_error != null) ...[
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppPalette.destructive)),
                ],
                const SizedBox(height: 8),

                // Icon Selector
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kPresetIcons.map((item) {
                    final isSelected = _selectedIcon == item['name'];
                    return InkWell(
                      onTap: () => setState(() => _selectedIcon = item['name'] as String),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isSelected ? colors.accentDim : colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                          border: Border.all(
                            color: isSelected ? colors.accent : colors.borderSubtle,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          item['icon'] as IconData,
                          size: 12,
                          color: isSelected ? colors.accent : colors.textMuted,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),

                // Add button
                InkWell(
                  onTap: _handleAdd,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Container(
                    width: double.infinity,
                    height: 38,
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(FeatherIcons.plus, size: 14, color: colors.isDark ? colors.background : Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          AppTranslations.get('add_preset_btn', lang),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

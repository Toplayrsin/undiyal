import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../data/database/backup_service.dart';
import '../../data/models/category.dart';
import '../../data/models/quick_preset.dart';
import '../../l10n/app_translations.dart';
import 'category_manager.dart';
import 'quick_preset_manager.dart';

class SettingsModal extends StatefulWidget {
  final String currentLanguage;
  final ThemeMode currentThemeMode;
  final double currentMonthlyBudget;
  final List<QuickLogPreset> presets;
  final List<CategoryItem> incomeCategories;
  final List<CategoryItem> expenseCategories;
  final void Function(String lang) onLanguageChanged;
  final VoidCallback onToggleTheme;
  final void Function(double budget) onBudgetChanged;
  final void Function(QuickLogPreset preset) onAddPreset;
  final void Function(String id) onDeletePreset;
  final void Function(String type, String name, String icon) onAddCategory;
  final void Function(String type, String id) onDeleteCategory;
  final VoidCallback onResetAllData;
  final VoidCallback onDatabaseRestored;

  const SettingsModal({
    super.key,
    required this.currentLanguage,
    required this.currentThemeMode,
    required this.currentMonthlyBudget,
    required this.presets,
    required this.incomeCategories,
    required this.expenseCategories,
    required this.onLanguageChanged,
    required this.onToggleTheme,
    required this.onBudgetChanged,
    required this.onAddPreset,
    required this.onDeletePreset,
    required this.onAddCategory,
    required this.onDeleteCategory,
    required this.onResetAllData,
    required this.onDatabaseRestored,
  });

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  late final TextEditingController _budgetController;
  String? _statusText;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _budgetController = TextEditingController(
      text: widget.currentMonthlyBudget.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _handleSaveBudget() {
    final budget = double.tryParse(_budgetController.text.trim());
    if (budget != null && budget >= 0) {
      widget.onBudgetChanged(budget);
      setState(() {
        _statusText = AppTranslations.get('target_saved_msg', widget.currentLanguage);
        _isError = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.currentLanguage;
    final isDark = widget.currentThemeMode == ThemeMode.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(FeatherIcons.settings, size: 17, color: colors.accent),
                    const SizedBox(width: 8),
                    Text(
                      AppTranslations.get('settings_title', lang),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 32,
                    height: 32,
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
          ),
          Divider(color: colors.borderSubtle, height: 1),

          // Scrollable Settings Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Message
                  if (_statusText != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: _isError ? colors.overdueBg : colors.accentDim,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(
                          color: _isError ? colors.overdueBorder : colors.accent,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isError ? FeatherIcons.alertTriangle : FeatherIcons.checkCircle,
                            size: 14,
                            color: _isError ? colors.overdueText : colors.accent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _statusText!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _isError ? colors.overdueText : colors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 1. Language Preference Section
                  _buildSectionHeading(AppTranslations.get('section_language', lang), colors),
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: colors.borderSubtle, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppTranslations.get('app_language_label', lang),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppTranslations.get('app_language_sub', lang),
                                style: TextStyle(fontSize: 11, color: colors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            _buildLangChip('en', 'English', widget.currentLanguage == 'en', colors),
                            const SizedBox(width: 6),
                            _buildLangChip('ta', 'தமிழ்', widget.currentLanguage == 'ta', colors),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 2. Appearance Section
                  _buildSectionHeading(AppTranslations.get('section_appearance', lang), colors),
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: colors.borderSubtle, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppTranslations.get('theme_mode_label', lang),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isDark ? 'DARK' : 'LIGHT',
                                style: TextStyle(fontSize: 11, color: colors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: widget.onToggleTheme,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: colors.surfaceElevated,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              border: Border.all(color: colors.border, width: 1),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isDark ? FeatherIcons.sun : FeatherIcons.moon,
                                  size: 14,
                                  color: colors.accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppTranslations.get('switch_theme_btn', lang, params: {'mode': isDark ? 'Light' : 'Dark'}),
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 3. 1-Tap Quick Log Presets Manager
                  QuickPresetManager(
                    presets: widget.presets,
                    incomeCategories: widget.incomeCategories,
                    expenseCategories: widget.expenseCategories,
                    language: lang,
                    onAddPreset: widget.onAddPreset,
                    onDeletePreset: widget.onDeletePreset,
                  ),

                  // 4. Custom Categories Manager
                  CategoryManager(
                    incomeCategories: widget.incomeCategories,
                    expenseCategories: widget.expenseCategories,
                    onAddCategory: widget.onAddCategory,
                    onDeleteCategory: widget.onDeleteCategory,
                  ),

                  // 5. Monthly Living Reserve (Safe to Spend Target)
                  _buildSectionHeading(AppTranslations.get('section_budget', lang), colors),
                  Container(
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
                          AppTranslations.get('monthly_fixed_needs_label', lang),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppTranslations.get('monthly_fixed_needs_sub', lang),
                          style: TextStyle(fontSize: 11, color: colors.textMuted, height: 1.4),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 38,
                                decoration: BoxDecoration(
                                  color: colors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                  border: Border.all(color: colors.border, width: 1),
                                ),
                                child: TextField(
                                  controller: _budgetController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  style: TextStyle(fontSize: 13, color: colors.textPrimary),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    prefixText: '₹ ',
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: _handleSaveBudget,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              child: Container(
                                height: 38,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: colors.accent,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  AppTranslations.get('save_target_btn', lang),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: colors.isDark ? colors.background : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 6. Silent Due Reminders
                  _buildSectionHeading(AppTranslations.get('silent_notification_label', lang), colors),
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: colors.borderSubtle, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppTranslations.get('silent_notification_label', lang),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppTranslations.get('silent_notification_sub', lang),
                                style: TextStyle(fontSize: 11, color: colors.textMuted, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors.accentDim,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                            border: Border.all(color: colors.accent, width: 1),
                          ),
                          child: Row(
                            children: [
                              Icon(FeatherIcons.bellOff, size: 12, color: colors.accent),
                              const SizedBox(width: 4),
                              Text(
                                '12:00 AM',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: colors.accent),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 7. SQLite Database Export
                  _buildSectionHeading(AppTranslations.get('section_export_sqlite', lang), colors),
                  Container(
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
                          AppTranslations.get('export_sqlite_label', lang),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppTranslations.get('export_sqlite_sub', lang),
                          style: TextStyle(fontSize: 11, color: colors.textMuted, height: 1.4),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () async {
                            final success = await BackupService.exportBackup();
                            setState(() {
                              _statusText = success
                                  ? AppTranslations.get('export_sqlite_success', lang)
                                  : 'Export failed';
                              _isError = !success;
                            });
                          },
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: colors.surfaceElevated,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              border: Border.all(color: colors.border, width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(FeatherIcons.download, size: 14, color: colors.accent),
                                const SizedBox(width: 6),
                                Text(
                                  AppTranslations.get('export_sqlite_btn', lang),
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 8. SQLite Database Import
                  _buildSectionHeading(AppTranslations.get('section_import_sqlite', lang), colors),
                  Container(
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
                          AppTranslations.get('import_sqlite_label', lang),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppTranslations.get('import_sqlite_sub', lang),
                          style: TextStyle(fontSize: 11, color: colors.textMuted, height: 1.4),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () async {
                            final success = await BackupService.restoreBackup();
                            if (success) {
                              widget.onDatabaseRestored();
                              setState(() {
                                _statusText = AppTranslations.get('import_sqlite_success', lang);
                                _isError = false;
                              });
                            }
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
                                Icon(
                                  FeatherIcons.upload,
                                  size: 14,
                                  color: colors.isDark ? colors.background : Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppTranslations.get('import_sqlite_btn', lang),
                                  style: TextStyle(
                                    fontSize: 12,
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

                  // 9. Reset to Starter Data
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 24),
                      child: InkWell(
                        onTap: () {
                          widget.onResetAllData();
                          setState(() {
                            _statusText = AppTranslations.get('reset_data_success', lang);
                            _isError = false;
                          });
                        },
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                            border: Border.all(color: colors.borderSubtle, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(FeatherIcons.rotateCcw, size: 12, color: colors.textMuted),
                              const SizedBox(width: 6),
                              Text(
                                AppTranslations.get('reset_data_btn', lang),
                                style: TextStyle(fontSize: 11, color: colors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, UntiyalThemeColors colors) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: colors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildLangChip(String code, String label, bool isSelected, UntiyalThemeColors colors) {
    return InkWell(
      onTap: () => widget.onLanguageChanged(code),
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent : colors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(
            color: isSelected ? colors.accent : colors.border,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? (colors.isDark ? colors.background : Colors.white) : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

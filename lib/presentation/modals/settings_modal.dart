import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/database/backup_service.dart';
import '../../l10n/app_translations.dart';
import '../providers/app_state_provider.dart';
import 'category_manager.dart';
import 'living_needs_modal.dart';
import 'quick_preset_manager.dart';

class SettingsModal extends ConsumerStatefulWidget {
  const SettingsModal({super.key});

  @override
  ConsumerState<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends ConsumerState<SettingsModal> {
  late final TextEditingController _budgetController;
  String? _statusText;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    final budget = ref.read(appStateProvider).budgetConfig.monthlyFixedExpenseTarget;
    _budgetController = TextEditingController(
      text: budget.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _handleSaveBudget(String lang) {
    final budget = double.tryParse(_budgetController.text.trim());
    if (budget != null && budget >= 0) {
      ref.read(appStateProvider.notifier).setMonthlyFixedBudget(budget);
      setState(() {
        _statusText = AppTranslations.get('target_saved_msg', lang);
        _isError = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final colors = context.colors;
    final lang = state.language;
    final isDark = state.themeMode == ThemeMode.dark;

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
                            _buildLangChip('en', 'English', lang == 'en', colors),
                            const SizedBox(width: 6),
                            _buildLangChip('ta', 'தமிழ்', lang == 'ta', colors),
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
                          onTap: () => notifier.toggleThemeMode(),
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
                    presets: state.quickPresets,
                    incomeCategories: state.incomeCategories,
                    expenseCategories: state.expenseCategories,
                    language: lang,
                    onAddPreset: notifier.addQuickLogPreset,
                    onDeletePreset: notifier.deleteQuickLogPreset,
                  ),

                  // 4. Custom Categories Manager
                  CategoryManager(
                    incomeCategories: state.incomeCategories,
                    expenseCategories: state.expenseCategories,
                    onAddCategory: notifier.addCategory,
                    onDeleteCategory: notifier.deleteCategory,
                  ),

                  // 5. Monthly Living Reserve (Cyclic Essentials + Fallback Target)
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
                        InkWell(
                          onTap: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: colors.surfaceElevated,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
                              ),
                              builder: (_) => const LivingNeedsModal(),
                            );
                          },
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: colors.accentDim,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              border: Border.all(color: colors.accent, width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(FeatherIcons.sliders, size: 14, color: colors.accent),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          AppTranslations.get('open_living_calc_btn', lang),
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.accent),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '₹${CurrencyFormatter.formatNumber(state.metrics.monthlyFixedReserve.round())}/mo',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: colors.accent),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (state.livingNeeds.isEmpty) ...[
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
                                onTap: () => _handleSaveBudget(lang),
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
                              notifier.loadInitialData();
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
                          notifier.resetAllData();
                          _budgetController.text = '0';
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
      onTap: () => ref.read(appStateProvider.notifier).setLanguage(code),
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

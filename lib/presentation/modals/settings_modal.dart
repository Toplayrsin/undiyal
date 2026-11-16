import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../data/database/backup_service.dart';
import '../../l10n/app_translations.dart';

class SettingsModal extends StatefulWidget {
  final String currentLanguage;
  final ThemeMode currentThemeMode;
  final double currentMonthlyBudget;
  final void Function(String lang) onLanguageChanged;
  final VoidCallback onToggleTheme;
  final void Function(double budget) onBudgetChanged;
  final VoidCallback onDatabaseRestored;

  const SettingsModal({
    super.key,
    required this.currentLanguage,
    required this.currentThemeMode,
    required this.currentMonthlyBudget,
    required this.onLanguageChanged,
    required this.onToggleTheme,
    required this.onBudgetChanged,
    required this.onDatabaseRestored,
  });

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  late final TextEditingController _budgetController;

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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.currentLanguage;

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
                AppTranslations.get('settings', lang),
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

          // 1. Language Preference
          Text(
            'Language / மொழி',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('English')),
                  selected: widget.currentLanguage == 'en',
                  selectedColor: colors.accent,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: widget.currentLanguage == 'en' ? AppPalette.mistWhite : colors.textPrimary,
                  ),
                  onSelected: (_) => widget.onLanguageChanged('en'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('தமிழ்')),
                  selected: widget.currentLanguage == 'ta',
                  selectedColor: colors.accent,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: widget.currentLanguage == 'ta' ? AppPalette.mistWhite : colors.textPrimary,
                  ),
                  onSelected: (_) => widget.onLanguageChanged('ta'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2. Monthly Fixed Expense Target (Reserve)
          Text(
            'Monthly Living Needs Reserve (₹)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _budgetController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.textPrimary),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    hintText: '15000',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  final budget = double.tryParse(_budgetController.text.trim());
                  if (budget != null && budget > 0) {
                    widget.onBudgetChanged(budget);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reserve target updated')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: AppPalette.mistWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                ),
                child: const Text('Update'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3. SQLite Database Backup & Restore
          Text(
            'SQLite Database Backup & Restore',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final success = await BackupService.exportBackup();
                    if (context.mounted && !success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to export backup')),
                      );
                    }
                  },
                  icon: const Icon(FeatherIcons.download, size: 16),
                  label: const Text('Export DB'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final success = await BackupService.restoreBackup();
                    if (context.mounted) {
                      if (success) {
                        widget.onDatabaseRestored();
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Database restored successfully!')),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Database restore cancelled or failed')),
                        );
                      }
                    }
                  },
                  icon: const Icon(FeatherIcons.upload, size: 16),
                  label: const Text('Restore DB'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

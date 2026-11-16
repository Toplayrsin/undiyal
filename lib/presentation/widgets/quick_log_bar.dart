import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/quick_preset.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';

class QuickLogBar extends StatelessWidget {
  final List<QuickLogPreset> presets;
  final String language;
  final void Function(QuickLogPreset preset) onPresetTap;

  const QuickLogBar({
    super.key,
    required this.presets,
    required this.language,
    required this.onPresetTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (presets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppTranslations.get('quick_1tap_log', language),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            Text(
              AppTranslations.get('quick_log_sub', language),
              style: TextStyle(fontSize: 11, color: colors.textFaint),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final preset = presets[index];
              final isIncome = preset.type == TransactionType.income;

              return InkWell(
                onTap: () => onPresetTap(preset),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(color: colors.borderSubtle, width: 1.0),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isIncome ? FeatherIcons.plusCircle : FeatherIcons.minusCircle,
                        size: 14,
                        color: isIncome ? colors.accent : colors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        preset.title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        CurrencyFormatter.format(preset.amount),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isIncome ? colors.accent : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

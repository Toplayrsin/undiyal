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
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets.map((preset) {
                final isIncome = preset.type == TransactionType.income;
                return SizedBox(
                  width: itemWidth,
                  child: InkWell(
                    onTap: () => onPresetTap(preset),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        border: Border.all(color: colors.borderSubtle, width: 1.0),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isIncome ? FeatherIcons.plusCircle : FeatherIcons.minusCircle,
                            size: 13,
                            color: isIncome ? colors.accent : colors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${preset.title} (${CurrencyFormatter.format(preset.amount)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

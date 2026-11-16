import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_translations.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final String language;
  final bool hasUrgentLoan;
  final void Function(int index) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.language,
    required this.hasUrgentLoan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final tabs = [
      {
        'label': AppTranslations.get('nav_overview', language),
        'icon': FeatherIcons.grid,
      },
      {
        'label': AppTranslations.get('nav_loans', language),
        'icon': FeatherIcons.repeat,
        'hasBadge': hasUrgentLoan,
      },
      {
        'label': AppTranslations.get('nav_cashflow', language),
        'icon': FeatherIcons.fileText,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.borderSubtle, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              final isSelected = currentIndex == index;
              final hasBadge = (tab['hasBadge'] as bool?) ?? false;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            tab['icon'] as IconData,
                            size: 20,
                            color: isSelected ? colors.accent : colors.textFaint,
                          ),
                          if (hasBadge)
                            Positioned(
                              top: -2,
                              right: -4,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AppPalette.destructive,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tab['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? colors.accent : colors.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

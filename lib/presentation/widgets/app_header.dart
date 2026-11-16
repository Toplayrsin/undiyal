import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_translations.dart';

class AppHeader extends StatelessWidget {
  final String language;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenSettings;

  const AppHeader({
    super.key,
    required this.language,
    required this.isDark,
    required this.onToggleTheme,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Branding & Calm Badge
          Row(
            children: [
              Text(
                AppTranslations.get('app_name', language),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.accentDim,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  AppTranslations.get('calm_badge', language),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                  ),
                ),
              ),
            ],
          ),

          // Action Icons (Apple HIG >= 44x44 touch targets)
          Row(
            children: [
              IconButton(
                onPressed: onToggleTheme,
                icon: Icon(
                  isDark ? FeatherIcons.sun : FeatherIcons.moon,
                  size: 18,
                  color: colors.textSecondary,
                ),
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.minTouchTarget,
                  minHeight: AppDimensions.minTouchTarget,
                ),
              ),
              IconButton(
                onPressed: onOpenSettings,
                icon: Icon(
                  FeatherIcons.settings,
                  size: 18,
                  color: colors.textSecondary,
                ),
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.minTouchTarget,
                  minHeight: AppDimensions.minTouchTarget,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

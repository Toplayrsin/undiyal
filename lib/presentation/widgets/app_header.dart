import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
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
    final todayStr = AppDateUtils.getTodayDateString();
    final dateFormatted = AppDateUtils.formatFriendlyDate(todayStr);

    return Container(
      padding: const EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: 10,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          bottom: BorderSide(color: colors.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo, App Title, and Date Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/untiyal.png',
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Image.asset(
                          'assets/undiyal.png',
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            FeatherIcons.shield,
                            size: 24,
                            color: colors.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'UNTIYAL',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$dateFormatted • ${AppTranslations.get('app_subtitle', language)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          // Top Action Buttons (Settings & Theme)
          Row(
            children: [
              _HeaderIconButton(
                icon: FeatherIcons.settings,
                color: colors.textPrimary,
                onTap: onOpenSettings,
              ),
              const SizedBox(width: 10),
              _HeaderIconButton(
                icon: isDark ? FeatherIcons.sun : FeatherIcons.moon,
                color: colors.accent,
                onTap: onToggleTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          shape: BoxShape.circle,
          border: Border.all(color: colors.border, width: 1),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}

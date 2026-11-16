import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/runway_calculator.dart';
import '../../l10n/app_translations.dart';

class SafeToSpendCard extends StatelessWidget {
  final RunwayMetrics metrics;
  final String language;

  const SafeToSpendCard({
    super.key,
    required this.metrics,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSurplus = metrics.hasSurplus;

    return Container(
      padding: AppDimensions.cardPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: isSurplus ? colors.accent.withOpacity(0.35) : colors.border,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Eyebrow & Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(FeatherIcons.shield, size: 14, color: colors.accent),
                  const SizedBox(width: 6),
                  Text(
                    AppTranslations.get('runway_eyebrow', language),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isSurplus ? colors.accentDim : colors.overdueBg,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  isSurplus
                      ? AppTranslations.get('available_surplus', language)
                      : 'Runway Gap',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSurplus ? colors.accent : AppPalette.destructive,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            AppTranslations.get('safe_to_spend_title', language),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),

          // Big Hero Figure
          Text(
            CurrencyFormatter.format(metrics.safeToSpend),
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isSurplus ? colors.accent : colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),

          // Calming Reassuring Message
          Text(
            isSurplus
                ? AppTranslations.get('safe_surplus_msg', language)
                : AppTranslations.get('safe_deficit_msg', language),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 18),

          Divider(color: colors.borderSubtle),
          const SizedBox(height: 14),

          // Have vs. Need 3-Column Breakdown
          Row(
            children: [
              // Have
              Expanded(
                child: _MetricColumn(
                  label: AppTranslations.get('how_much_i_have', language),
                  value: CurrencyFormatter.format(metrics.currentCash),
                  color: colors.textPrimary,
                  icon: FeatherIcons.creditCard,
                ),
              ),
              Container(width: 1, height: 36, color: colors.borderSubtle),
              // Loan dues
              Expanded(
                child: _MetricColumn(
                  label: AppTranslations.get('committed_debt_due', language),
                  value: CurrencyFormatter.format(metrics.committedDebtDue),
                  color: colors.textSecondary,
                  icon: FeatherIcons.calendar,
                ),
              ),
              Container(width: 1, height: 36, color: colors.borderSubtle),
              // Living Reserve
              Expanded(
                child: _MetricColumn(
                  label: AppTranslations.get('fixed_home_reserve', language),
                  value: CurrencyFormatter.format(metrics.monthlyFixedReserve),
                  color: colors.textSecondary,
                  icon: FeatherIcons.home,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MetricColumn({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: colors.textFaint),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: colors.textFaint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

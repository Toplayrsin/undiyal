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
  final VoidCallback? onTapLivingReserve;

  const SafeToSpendCard({
    super.key,
    required this.metrics,
    required this.language,
    this.onTapLivingReserve,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Eyebrow + Title & Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(FeatherIcons.shield, size: 11, color: colors.accent),
                        const SizedBox(width: 5),
                        Text(
                          AppTranslations.get('runway_eyebrow', language),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslations.get('safe_to_spend_title', language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.accentDim,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  border: Border.all(color: colors.borderSubtle, width: 1),
                ),
                child: Text(
                  AppTranslations.get('available_surplus', language),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                  ),
                ),
              ),
            ],
          ),

          // Big Amount Hero
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  CurrencyFormatter.formatNumber(metrics.safeToSpend.round()),
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // Explanation Text
          Text(
            AppTranslations.get('safe_to_spend_desc', language),
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          // 2x2 Stress-Free Breakdown Grid: Cash in hand, Loan commitments, Living reserve, Money lent out
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.borderSubtle, width: 1),
              ),
            ),
            child: Row(
              children: [
                // Col 1: Cash in hand & Living Needs Reserve
                Expanded(
                  child: Column(
                    children: [
                      _GridItem(
                        icon: FeatherIcons.dollarSign,
                        iconColor: colors.textSecondary,
                        label: AppTranslations.get('how_much_i_have', language),
                        value: '₹${CurrencyFormatter.formatNumber(metrics.currentCash.round())}',
                        valueColor: colors.textPrimary,
                      ),
                      const SizedBox(height: 8),
                      _GridItem(
                        icon: FeatherIcons.home,
                        iconColor: colors.accent,
                        label: AppTranslations.get('fixed_home_reserve', language),
                        value: '-₹${CurrencyFormatter.formatNumber(metrics.monthlyFixedReserve.round())}',
                        valueColor: colors.textPrimary,
                        onTap: onTapLivingReserve,
                        trailingIcon: onTapLivingReserve != null ? FeatherIcons.sliders : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Col 2: Committed Loan Dues & Money Lent Out
                Expanded(
                  child: Column(
                    children: [
                      _GridItem(
                        icon: FeatherIcons.clock,
                        iconColor: colors.secondary,
                        label: AppTranslations.get('committed_debt_due', language),
                        value: '-₹${CurrencyFormatter.formatNumber(metrics.committedDebtDue.round())}',
                        valueColor: colors.secondary,
                      ),
                      const SizedBox(height: 8),
                      _GridItem(
                        icon: FeatherIcons.arrowUpRight,
                        iconColor: colors.accent,
                        label: AppTranslations.get('money_lent_out', language),
                        value: '+₹${CurrencyFormatter.formatNumber(metrics.totalMoneyLentOut.round())}',
                        valueColor: colors.accent,
                      ),
                    ],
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

class _GridItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;
  final VoidCallback? onTap;
  final IconData? trailingIcon;

  const _GridItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
    this.onTap,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final card = Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(color: colors.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 11, color: iconColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 4),
                Icon(trailingIcon, size: 10, color: colors.accent),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: card,
    );
  }
}

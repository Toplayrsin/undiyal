import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/loan.dart';
import '../../l10n/app_translations.dart';
import '../providers/app_state_provider.dart';
import '../widgets/loan_card.dart';

class LoansScreen extends ConsumerStatefulWidget {
  final VoidCallback onAddLoan;
  final void Function(Loan loan) onRecordPayment;

  const LoansScreen({
    super.key,
    required this.onAddLoan,
    required this.onRecordPayment,
  });

  @override
  ConsumerState<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends ConsumerState<LoansScreen> {
  LoanType _selectedTab = LoanType.borrowed;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;

    final filteredLoans = state.loans.where((l) => l.type == _selectedTab).toList();
    final totalRemaining = filteredLoans.fold(0.0, (sum, l) => sum + l.remainingBalance);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddLoan,
        backgroundColor: colors.accent,
        foregroundColor: AppPalette.mistWhite,
        icon: const Icon(FeatherIcons.plus, size: 18),
        label: Text(
          AppTranslations.get('add_loan_btn', lang),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        children: [
          // Segmented Toggle: Debts I Owe vs. Money Lent
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    label: AppTranslations.get('borrowed_tab', lang),
                    isSelected: _selectedTab == LoanType.borrowed,
                    onTap: () => setState(() => _selectedTab = LoanType.borrowed),
                  ),
                ),
                Expanded(
                  child: _SegmentButton(
                    label: AppTranslations.get('lent_tab', lang),
                    isSelected: _selectedTab == LoanType.lent,
                    onTap: () => setState(() => _selectedTab = LoanType.lent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Total Summary Card
          Container(
            padding: AppDimensions.cardPadding,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedTab == LoanType.borrowed
                          ? AppTranslations.get('pending_debt', lang)
                          : AppTranslations.get('money_lent_out', lang),
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(totalRemaining),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.badgeBg,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  ),
                  child: Text(
                    '${filteredLoans.length} active',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.badgeText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Loan Cards Feed
          if (filteredLoans.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              ),
              child: Center(
                child: Text(
                  AppTranslations.get('empty_loans', lang),
                  style: TextStyle(fontSize: 13, color: colors.textMuted),
                ),
              ),
            )
          else
            ...filteredLoans.map((loan) {
              return LoanCard(
                loan: loan,
                language: lang,
                onRecordPayment: () => widget.onRecordPayment(loan),
                onDelete: () {
                  ref.read(appStateProvider.notifier).deleteLoan(loan.id);
                },
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        height: AppDimensions.minTouchTarget,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? colors.surfaceElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 4)]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? colors.textPrimary : colors.textFaint,
          ),
        ),
      ),
    );
  }
}

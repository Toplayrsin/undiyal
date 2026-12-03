import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/living_need.dart';
import '../../l10n/app_translations.dart';
import '../providers/app_state_provider.dart';

class LivingNeedsModal extends ConsumerStatefulWidget {
  const LivingNeedsModal({super.key});

  @override
  ConsumerState<LivingNeedsModal> createState() => _LivingNeedsModalState();
}

class _LivingNeedsModalState extends ConsumerState<LivingNeedsModal> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _cycleDaysController = TextEditingController(text: '30');
  final TextEditingController _lastPaidController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _cycleDaysController.dispose();
    _lastPaidController.dispose();
    super.dispose();
  }

  void _applyTemplate(String title, int days, {String? suggestedAmount}) {
    setState(() {
      _titleController.text = title;
      _cycleDaysController.text = days.toString();
      if (suggestedAmount != null && _amountController.text.trim().isEmpty) {
        _amountController.text = suggestedAmount;
      }
      _error = null;
    });
  }

  void _handleAddItem() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final cycleDays = int.tryParse(_cycleDaysController.text.trim());
    final lastPaid = _lastPaidController.text.trim();

    if (title.isEmpty) {
      setState(() => _error = 'Please enter an essential name (e.g. Gas Cylinder, Rice)');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Please enter a valid cost amount');
      return;
    }
    if (cycleDays == null || cycleDays <= 0) {
      setState(() => _error = 'Please enter valid cycle days (e.g. 40)');
      return;
    }

    final item = LivingNeedItem(
      id: 'need-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      amount: amount,
      cycleDays: cycleDays,
      lastPaidDate: lastPaid.isEmpty ? null : lastPaid,
    );

    ref.read(appStateProvider.notifier).addLivingNeed(item);
    setState(() {
      _titleController.clear();
      _amountController.clear();
      _cycleDaysController.text = '30';
      _lastPaidController.clear();
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final colors = context.colors;
    final lang = state.language;
    final items = state.livingNeeds;
    final totalMonthly = items.fold(0.0, (sum, i) => sum + i.monthlyReserve);
    final totalDaily = items.fold(0.0, (sum, i) => sum + i.dailyReserve);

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
                Expanded(
                  child: Row(
                    children: [
                      Icon(FeatherIcons.home, size: 17, color: colors.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppTranslations.get('living_needs_calc_title', lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: colors.surfaceSubtle, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Icon(FeatherIcons.x, size: 16, color: colors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.borderSubtle),

          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppTranslations.get('living_needs_calc_desc', lang),
                    style: TextStyle(fontSize: 12, height: 1.45, color: colors.textMuted),
                  ),
                  const SizedBox(height: 12),

                  // Summary Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.accentDim,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: colors.border, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppTranslations.get('monthly_reserve_total', lang),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹${CurrencyFormatter.formatNumber(totalMonthly.round())}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: colors.accent,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppTranslations.get('daily_set_aside', lang),
                              style: TextStyle(fontSize: 10, color: colors.textMuted),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹${totalDaily.toStringAsFixed(1)} / ${AppTranslations.get('day_unit', lang)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Existing Items List
                  if (items.isNotEmpty) ...[
                    Text(
                      AppTranslations.get('your_essentials', lang).toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...items.map((item) {
                      final daysLeft = item.daysRemaining;
                      final isDueSoon = daysLeft != null && daysLeft <= 5;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                          border: Border.all(
                            color: isDueSoon ? colors.secondary : colors.border,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '₹${CurrencyFormatter.formatNumber(item.amount.round())} / ${item.cycleDays} ${AppTranslations.get('days_unit', lang)}  •  ₹${item.dailyReserve.toStringAsFixed(1)}/${AppTranslations.get('day_unit', lang)}',
                                        style: TextStyle(fontSize: 11, color: colors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '₹${CurrencyFormatter.formatNumber(item.monthlyReserve.round())}/mo',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: colors.accent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => ref.read(appStateProvider.notifier).deleteLivingNeed(item.id),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(FeatherIcons.trash2, size: 15, color: AppPalette.destructive),
                                  ),
                                ),
                              ],
                            ),
                            if (daysLeft != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isDueSoon ? colors.urgentBg : colors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                    ),
                                    child: Text(
                                      daysLeft < 0
                                          ? AppTranslations.get('overdue_days', lang, params: {'days': '${daysLeft.abs()}'})
                                          : daysLeft == 0
                                              ? AppTranslations.get('due_today', lang)
                                              : AppTranslations.get('days_left_refill', lang, params: {'days': '$daysLeft'}),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isDueSoon ? colors.urgentText : colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      ref.read(appStateProvider.notifier).updateLivingNeed(
                                        item.copyWith(lastPaidDate: AppDateUtils.getTodayDateString()),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: colors.accentDim,
                                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                      ),
                                      child: Text(
                                        AppTranslations.get('refilled_today_btn', lang),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: colors.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                  ],

                  // Add New Essential Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: colors.border, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '+ ${AppTranslations.get('add_essential_btn', lang).toUpperCase()}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Quick Templates
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _TemplateChip(
                              label: 'Gas Cylinder (40d)',
                              onTap: () => _applyTemplate('Gas Cylinder', 40, suggestedAmount: '900'),
                              colors: colors,
                            ),
                            _TemplateChip(
                              label: 'Rice Bag (30d)',
                              onTap: () => _applyTemplate('Rice & Provisions', 30, suggestedAmount: '1500'),
                              colors: colors,
                            ),
                            _TemplateChip(
                              label: 'EB Bill (60d)',
                              onTap: () => _applyTemplate('EB / Electricity', 60, suggestedAmount: '600'),
                              colors: colors,
                            ),
                            _TemplateChip(
                              label: 'House Rent (30d)',
                              onTap: () => _applyTemplate('House Rent', 30),
                              colors: colors,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Title
                        _buildInput(
                          controller: _titleController,
                          hint: AppTranslations.get('essential_name_placeholder', lang),
                          colors: colors,
                        ),
                        const SizedBox(height: 8),

                        // Amount + Cycle Days Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildInput(
                                controller: _amountController,
                                hint: AppTranslations.get('essential_amount_placeholder', lang),
                                colors: colors,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                prefixText: '₹ ',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildInput(
                                controller: _cycleDaysController,
                                hint: AppTranslations.get('cycle_days_placeholder', lang),
                                colors: colors,
                                keyboardType: TextInputType.number,
                                suffixText: ' days',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Cycle quick chips
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [7, 15, 30, 40, 45, 60].map((d) {
                            return InkWell(
                              onTap: () => setState(() => _cycleDaysController.text = d.toString()),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                  border: Border.all(color: colors.borderSubtle, width: 1),
                                ),
                                child: Text(
                                  '${d}d',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.textSecondary),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),

                        // Optional Last Bought Date
                        Row(
                          children: [
                            Expanded(
                              child: _buildInput(
                                controller: _lastPaidController,
                                hint: AppTranslations.get('last_refill_optional', lang),
                                colors: colors,
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => setState(() => _lastPaidController.text = AppDateUtils.getTodayDateString()),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                decoration: BoxDecoration(
                                  color: colors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                  border: Border.all(color: colors.border, width: 1),
                                ),
                                child: Text(
                                  AppTranslations.get('today_btn', lang),
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.accent),
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _error!,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppPalette.destructive),
                          ),
                        ],
                        const SizedBox(height: 10),

                        SizedBox(
                          width: double.infinity,
                          child: InkWell(
                            onTap: _handleAddItem,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                color: colors.accent,
                                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                AppTranslations.get('add_essential_btn', lang),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0B1418),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required UntiyalThemeColors colors,
    TextInputType? keyboardType,
    String? prefixText,
    String? suffixText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(fontSize: 13, color: colors.textPrimary),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          prefixText: prefixText,
          suffixText: suffixText,
          hintStyle: TextStyle(fontSize: 12, color: colors.textMuted),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
    );
  }
}

class _TemplateChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final UntiyalThemeColors colors;

  const _TemplateChip({
    required this.label,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: colors.accentDim,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(color: colors.borderSubtle, width: 1),
        ),
        child: Text(
          '+ $label',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.accent),
        ),
      ),
    );
  }
}

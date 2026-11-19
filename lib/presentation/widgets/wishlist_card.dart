import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/wishlist_goal.dart';
import '../../l10n/app_translations.dart';

final List<Map<String, dynamic>> kGoalIcons = [
  {'name': 'battery-charging', 'icon': FeatherIcons.batteryCharging},
  {'name': 'smartphone', 'icon': FeatherIcons.smartphone},
  {'name': 'hard-drive', 'icon': FeatherIcons.hardDrive},
  {'name': 'shield', 'icon': FeatherIcons.shield},
  {'name': 'headphones', 'icon': FeatherIcons.headphones},
  {'name': 'watch', 'icon': FeatherIcons.watch},
  {'name': 'camera', 'icon': FeatherIcons.camera},
  {'name': 'gift', 'icon': FeatherIcons.gift},
  {'name': 'package', 'icon': FeatherIcons.package},
  {'name': 'tv', 'icon': FeatherIcons.tv},
  {'name': 'cpu', 'icon': FeatherIcons.cpu},
  {'name': 'tool', 'icon': FeatherIcons.settings},
  {'name': 'shopping-bag', 'icon': FeatherIcons.shoppingBag},
  {'name': 'monitor', 'icon': FeatherIcons.monitor},
];

IconData getFeatherIconByName(String? name) {
  for (final item in kGoalIcons) {
    if (item['name'] == name) return item['icon'] as IconData;
  }
  return FeatherIcons.gift;
}

class WishlistCard extends StatefulWidget {
  final List<WishlistGoal> goals;
  final double safeToSpend;
  final String language;
  final void Function(WishlistGoal goal) onAddGoal;
  final void Function(String id) onDeleteGoal;
  final void Function(String id) onPurchaseGoal;

  const WishlistCard({
    super.key,
    required this.goals,
    required this.safeToSpend,
    required this.language,
    required this.onAddGoal,
    required this.onDeleteGoal,
    required this.onPurchaseGoal,
  });

  @override
  State<WishlistCard> createState() => _WishlistCardState();
}

class _WishlistCardState extends State<WishlistCard> {
  bool _showCompleted = false;

  void _openAddGoalModal() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => _AddWishlistGoalModal(
        language: widget.language,
        onSave: widget.onAddGoal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;
    final activeGoals = widget.goals.where((g) => !g.isPurchased).toList();
    final completedGoals = widget.goals.where((g) => g.isPurchased).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title, Subtitle & "+ Add Goal"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(FeatherIcons.gift, size: 15, color: colors.accent),
                        const SizedBox(width: 6),
                        Text(
                          AppTranslations.get('wishlist_title', lang),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslations.get('wishlist_sub', lang),
                      style: TextStyle(fontSize: 11, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _openAddGoalModal,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: colors.accentDim,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    border: Border.all(color: colors.accent, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(FeatherIcons.plus, size: 13, color: colors.accent),
                      const SizedBox(width: 4),
                      Text(
                        AppTranslations.get('add_wishlist_btn', lang),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Content
          if (widget.goals.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: colors.borderSubtle, width: 1),
              ),
              child: Column(
                children: [
                  Icon(FeatherIcons.shoppingBag, size: 20, color: colors.textMuted),
                  const SizedBox(height: 6),
                  Text(
                    AppTranslations.get('no_wishlist_items', lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: colors.textMuted, height: 1.4),
                  ),
                ],
              ),
            )
          else ...[
            if (activeGoals.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: colors.borderSubtle, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(FeatherIcons.award, size: 16, color: colors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppTranslations.get('all_goals_completed', lang),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.textSecondary),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...activeGoals.map((g) => _buildGoalItem(g, false, colors, lang)),

            // Completed Section Toggle
            if (completedGoals.isNotEmpty) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => _showCompleted = !_showCompleted),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(color: colors.borderSubtle, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(FeatherIcons.checkCircle, size: 13, color: colors.accent),
                          const SizedBox(width: 6),
                          Text(
                            AppTranslations.get('completed_goals_toggle', lang, params: {'count': '${completedGoals.length}'}),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textPrimary),
                          ),
                        ],
                      ),
                      Icon(
                        _showCompleted ? FeatherIcons.chevronUp : FeatherIcons.chevronDown,
                        size: 14,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showCompleted)
                ...completedGoals.map((g) => _buildGoalItem(g, true, colors, lang)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildGoalItem(WishlistGoal goal, bool isPurchased, UntiyalThemeColors colors, String lang) {
    final progressRatio = goal.targetAmount > 0 ? (widget.safeToSpend / goal.targetAmount).clamp(0.0, 1.0) : 0.0;
    final percent = isPurchased ? 100 : (progressRatio * 100).round();
    final isReady = !isPurchased && percent >= 100;
    final neededAmount = (goal.targetAmount - widget.safeToSpend).clamp(0.0, double.infinity);
    final iconData = getFeatherIconByName(goal.icon);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: isReady ? colors.accent : colors.borderSubtle,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Icon, Title, Badge, Price, Delete
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isReady
                      ? colors.accentDim
                      : isPurchased
                          ? colors.surfaceElevated
                          : colors.surface,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  iconData,
                  size: 14,
                  color: isPurchased ? colors.textMuted : isReady ? colors.accent : colors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            goal.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              decoration: isPurchased ? TextDecoration.lineThrough : null,
                              color: isPurchased ? colors.textMuted : colors.textPrimary,
                            ),
                          ),
                        ),
                        if (isPurchased) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: colors.surfaceElevated,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                              border: Border.all(color: colors.borderSubtle, width: 0.5),
                            ),
                            child: Text(
                              AppTranslations.get('wishlist_item_purchased', lang),
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: colors.textMuted),
                            ),
                          ),
                        ] else if (isReady) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: colors.accentDim,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                              border: Border.all(color: colors.accent, width: 0.5),
                            ),
                            child: Text(
                              AppTranslations.get('ready_to_buy', lang),
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: colors.accent),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (goal.notes != null && goal.notes!.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        goal.notes!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: colors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '₹${CurrencyFormatter.formatNumber(goal.targetAmount.round())}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isPurchased ? colors.textMuted : colors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => widget.onDeleteGoal(goal.id),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  child: const Icon(FeatherIcons.trash2, size: 13, color: AppPalette.destructive),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: colors.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(
                isPurchased ? colors.textMuted : isReady ? colors.accent : colors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Progress Meta Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isPurchased
                    ? AppTranslations.get('wishlist_item_purchased', lang)
                    : isReady
                        ? AppTranslations.get('funding_progress', lang, params: {'percent': '100'})
                        : AppTranslations.get('funding_progress', lang, params: {'percent': '$percent'}),
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: colors.textMuted),
              ),
              if (!isPurchased && !isReady)
                Text(
                  AppTranslations.get('need_more_surplus', lang, params: {'needed': CurrencyFormatter.formatNumber(neededAmount.round())}),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.secondary),
                ),
            ],
          ),

          // Buy & Log Button
          if (isReady) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () => widget.onPurchaseGoal(goal.id),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FeatherIcons.checkCircle,
                      size: 13,
                      color: colors.isDark ? colors.background : Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${AppTranslations.get('buy_and_log_btn', lang)} (₹${CurrencyFormatter.formatNumber(goal.targetAmount.round())})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.isDark ? colors.background : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AddWishlistGoalModal extends StatefulWidget {
  final String language;
  final void Function(WishlistGoal goal) onSave;

  const _AddWishlistGoalModal({
    required this.language,
    required this.onSave,
  });

  @override
  State<_AddWishlistGoalModal> createState() => _AddWishlistGoalModalState();
}

class _AddWishlistGoalModalState extends State<_AddWishlistGoalModal> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _selectedIcon = 'battery-charging';
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    final price = double.tryParse(_priceController.text.trim());

    if (title.isEmpty) {
      setState(() => _error = AppTranslations.get('wishlist_item_placeholder', widget.language));
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = 'Please enter a valid target price');
      return;
    }

    widget.onSave(WishlistGoal(
      id: 'wish_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      targetAmount: price,
      icon: _selectedIcon,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    ));

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lang = widget.language;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(FeatherIcons.gift, size: 16, color: colors.accent),
                    const SizedBox(width: 8),
                    Text(
                      AppTranslations.get('modal_add_wishlist_title', lang),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(FeatherIcons.x, size: 16),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // Item Name
            Text(
              AppTranslations.get('wishlist_item_name', lang),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _titleController,
              style: TextStyle(fontSize: 13, color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: AppTranslations.get('wishlist_item_placeholder', lang),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusSm)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 10),

            // Target Price
            Text(
              AppTranslations.get('wishlist_target_price', lang),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(fontSize: 13, color: colors.textPrimary),
              decoration: InputDecoration(
                prefixText: '₹ ',
                hintText: AppTranslations.get('wishlist_price_placeholder', lang),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusSm)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 10),

            // Notes
            Text(
              'Optional Note',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _notesController,
              style: TextStyle(fontSize: 13, color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: AppTranslations.get('wishlist_notes_placeholder', lang),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusSm)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppPalette.destructive)),
            ],

            const SizedBox(height: 10),
            // Choose Icon
            Text(
              'Choose Icon',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kGoalIcons.map((item) {
                final isSelected = _selectedIcon == item['name'];
                return InkWell(
                  onTap: () => setState(() => _selectedIcon = item['name'] as String),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.accentDim : colors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                      border: Border.all(
                        color: isSelected ? colors.accent : colors.borderSubtle,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      item['icon'] as IconData,
                      size: 15,
                      color: isSelected ? colors.accent : colors.textMuted,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Save Button
            InkWell(
              onTap: _handleSave,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              child: Container(
                width: double.infinity,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FeatherIcons.check, size: 14, color: colors.isDark ? colors.background : Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      AppTranslations.get('save_wishlist_item', lang),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.isDark ? colors.background : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

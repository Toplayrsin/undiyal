import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category.dart';

final List<Map<String, dynamic>> kCategoryIcons = [
  {'name': 'tag', 'icon': FeatherIcons.tag},
  {'name': 'navigation', 'icon': FeatherIcons.navigation},
  {'name': 'briefcase', 'icon': FeatherIcons.briefcase},
  {'name': 'droplet', 'icon': FeatherIcons.droplet},
  {'name': 'tool', 'icon': FeatherIcons.settings},
  {'name': 'home', 'icon': FeatherIcons.home},
  {'name': 'users', 'icon': FeatherIcons.users},
  {'name': 'user', 'icon': FeatherIcons.user},
  {'name': 'cpu', 'icon': FeatherIcons.cpu},
  {'name': 'credit-card', 'icon': FeatherIcons.creditCard},
  {'name': 'coffee', 'icon': FeatherIcons.coffee},
  {'name': 'shopping-bag', 'icon': FeatherIcons.shoppingBag},
  {'name': 'gift', 'icon': FeatherIcons.gift},
];

IconData getCatIcon(String iconName) {
  for (final item in kCategoryIcons) {
    if (item['name'] == iconName) return item['icon'] as IconData;
  }
  return FeatherIcons.tag;
}

class CategoryManager extends StatefulWidget {
  final List<CategoryItem> incomeCategories;
  final List<CategoryItem> expenseCategories;
  final void Function(String type, String name, String icon) onAddCategory;
  final void Function(String type, String id) onDeleteCategory;

  const CategoryManager({
    super.key,
    required this.incomeCategories,
    required this.expenseCategories,
    required this.onAddCategory,
    required this.onDeleteCategory,
  });

  @override
  State<CategoryManager> createState() => _CategoryManagerState();
}

class _CategoryManagerState extends State<CategoryManager> {
  String _activeTab = 'income'; // 'income' | 'expense'
  final TextEditingController _nameController = TextEditingController();
  String _selectedIcon = 'tag';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleAdd() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.onAddCategory(_activeTab, name, _selectedIcon);
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final currentList = _activeTab == 'income' ? widget.incomeCategories : widget.expenseCategories;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: colors.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage Custom Categories',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            'Add or delete specific categories for your income and expenses.',
            style: TextStyle(fontSize: 11, color: colors.textMuted),
          ),
          const SizedBox(height: 10),

          // Switcher: Income Categories vs Expense Categories
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeTab = 'income'),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _activeTab == 'income' ? colors.accentDim : colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      border: Border.all(
                        color: _activeTab == 'income' ? colors.accent : colors.border,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Income Categories (${widget.incomeCategories.length})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _activeTab == 'income' ? colors.textPrimary : colors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeTab = 'expense'),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _activeTab == 'expense' ? colors.secondaryDim : colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      border: Border.all(
                        color: _activeTab == 'expense' ? colors.secondary : colors.border,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Expense Categories (${widget.expenseCategories.length})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _activeTab == 'expense' ? colors.textPrimary : colors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Category Badges List
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: currentList.map((cat) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  border: Border.all(color: colors.border, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(getCatIcon(cat.icon), size: 11, color: colors.accent),
                    const SizedBox(width: 5),
                    Text(
                      cat.name,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textPrimary),
                    ),
                    if (!cat.isDefault) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => widget.onDeleteCategory(_activeTab, cat.id),
                        child: Icon(FeatherIcons.x, size: 11, color: colors.textMuted),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Add Form
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderSubtle, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+ Add New ${_activeTab == 'income' ? 'Income' : 'Expense'} Category',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textSecondary),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: TextField(
                          controller: _nameController,
                          style: TextStyle(fontSize: 12, color: colors.textPrimary),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'e.g. ${_activeTab == 'income' ? 'Weekend Catering' : 'Tea & Snacks'}',
                            hintStyle: TextStyle(fontSize: 12, color: colors.textMuted),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _handleAdd,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: colors.isDark ? colors.background : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Icon Picker
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: kCategoryIcons.map((item) {
                    final isSelected = _selectedIcon == item['name'];
                    return InkWell(
                      onTap: () => setState(() => _selectedIcon = item['name'] as String),
                      borderRadius: BorderRadius.circular(13),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: isSelected ? colors.accentDim : colors.surfaceElevated,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? colors.accent : colors.borderSubtle,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          item['icon'] as IconData,
                          size: 12,
                          color: isSelected ? colors.accent : colors.textMuted,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'transaction.dart';

class QuickLogPreset {
  final String id;
  final TransactionType type;
  final String title;
  final double amount;
  final String icon;
  final String? categoryId;
  final String? categoryName;

  const QuickLogPreset({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.icon,
    this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.key,
        'title': title,
        'amount': amount,
        'icon': icon,
        'categoryId': categoryId,
        'categoryName': categoryName,
      };

  factory QuickLogPreset.fromMap(Map<String, dynamic> map) => QuickLogPreset(
        id: map['id'] as String,
        type: TransactionTypeExtension.fromString(map['type'] as String),
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        icon: map['icon'] as String,
        categoryId: map['categoryId'] as String?,
        categoryName: map['categoryName'] as String?,
      );
}

class UserBudgetConfig {
  final double monthlyFixedExpenseTarget;
  final double discretionaryBufferRatio;

  const UserBudgetConfig({
    this.monthlyFixedExpenseTarget = 15000.0,
    this.discretionaryBufferRatio = 0.15,
  });

  Map<String, dynamic> toMap() => {
        'monthlyFixedExpenseTarget': monthlyFixedExpenseTarget,
        'discretionaryBufferRatio': discretionaryBufferRatio,
      };

  factory UserBudgetConfig.fromMap(Map<String, dynamic> map) => UserBudgetConfig(
        monthlyFixedExpenseTarget:
            (map['monthlyFixedExpenseTarget'] as num?)?.toDouble() ?? 15000.0,
        discretionaryBufferRatio:
            (map['discretionaryBufferRatio'] as num?)?.toDouble() ?? 0.15,
      );
}

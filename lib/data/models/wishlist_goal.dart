class WishlistGoal {
  final String id;
  final String title;
  final double targetAmount;
  final String? icon;
  final String? notes;
  final bool isPurchased;
  final String? purchasedDate;

  const WishlistGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.icon,
    this.notes,
    this.isPurchased = false,
    this.purchasedDate,
  });

  WishlistGoal copyWith({
    String? id,
    String? title,
    double? targetAmount,
    String? icon,
    String? notes,
    bool? isPurchased,
    String? purchasedDate,
  }) {
    return WishlistGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      icon: icon ?? this.icon,
      notes: notes ?? this.notes,
      isPurchased: isPurchased ?? this.isPurchased,
      purchasedDate: purchasedDate ?? this.purchasedDate,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'icon': icon,
        'notes': notes,
        'isPurchased': isPurchased ? 1 : 0,
        'purchasedDate': purchasedDate,
      };

  factory WishlistGoal.fromMap(Map<String, dynamic> map) => WishlistGoal(
        id: map['id'] as String,
        title: map['title'] as String,
        targetAmount: (map['targetAmount'] as num).toDouble(),
        icon: map['icon'] as String?,
        notes: map['notes'] as String?,
        isPurchased: (map['isPurchased'] as int?) == 1,
        purchasedDate: map['purchasedDate'] as String?,
      );
}

import 'package:hive/hive.dart';

part 'budget.g.dart';

@HiveType(typeId: 3)
class Budget extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String category;

  @HiveField(2)
  double limit;

  @HiveField(3)
  double spent;

  @HiveField(4)
  String month;

  @HiveField(5)
  int year;

  @HiveField(6)
  String? icon;

  @HiveField(7)
  int color;

  @HiveField(8)
  DateTime createdAt;

  Budget({
    required this.id,
    required this.category,
    required this.limit,
    this.spent = 0.0,
    required this.month,
    required this.year,
    this.icon,
    this.color = 0xFF00B894,
    required this.createdAt,
  });

  double get remaining => limit - spent;
  double get percentageUsed => limit > 0 ? (spent / limit * 100).clamp(0, 100) : 0;
  bool get isOverBudget => spent > limit;
  bool get isNearLimit => percentageUsed >= 90 && !isOverBudget;

  Budget copyWith({
    String? id,
    String? category,
    double? limit,
    double? spent,
    String? month,
    int? year,
    String? icon,
    int? color,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      limit: limit ?? this.limit,
      spent: spent ?? this.spent,
      month: month ?? this.month,
      year: year ?? this.year,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BudgetTemplate {
  final String category;
  final String icon;
  final int color;
  final double defaultLimit;

  BudgetTemplate({
    required this.category,
    required this.icon,
    required this.color,
    required this.defaultLimit,
  });
}

final List<BudgetTemplate> defaultBudgetTemplates = [
  BudgetTemplate(category: 'Food', icon: 'restaurant', color: 0xFFFF6B6B, defaultLimit: 10000),
  BudgetTemplate(category: 'Transportation', icon: 'directions_car', color: 0xFF3B82F6, defaultLimit: 4000),
  BudgetTemplate(category: 'Bills', icon: 'receipt', color: 0xFFF59E0B, defaultLimit: 8000),
  BudgetTemplate(category: 'Shopping', icon: 'shopping_bag', color: 0xFF8B5CF6, defaultLimit: 3000),
  BudgetTemplate(category: 'Entertainment', icon: 'movie', color: 0xFFEC4899, defaultLimit: 2500),
  BudgetTemplate(category: 'Emergency', icon: 'warning', color: 0xFFEF4444, defaultLimit: 5000),
  BudgetTemplate(category: 'Savings', icon: 'savings', color: 0xFF00B894, defaultLimit: 7000),
  BudgetTemplate(category: 'Health', icon: 'local_hospital', color: 0xFF10B981, defaultLimit: 3000),
  BudgetTemplate(category: 'Education', icon: 'school', color: 0xFF6366F1, defaultLimit: 2000),
  BudgetTemplate(category: 'Subscriptions', icon: 'subscriptions', color: 0xFF14B8A6, defaultLimit: 1500),
];

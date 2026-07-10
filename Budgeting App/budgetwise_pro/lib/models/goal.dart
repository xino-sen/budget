import 'package:hive/hive.dart';

part 'goal.g.dart';

@HiveType(typeId: 2)
class Goal extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double targetAmount;

  @HiveField(3)
  double currentSavings;

  @HiveField(4)
  double monthlySavingsPlan;

  @HiveField(5)
  DateTime deadline;

  @HiveField(6)
  String priority;

  @HiveField(7)
  String category;

  @HiveField(8)
  String? imageUrl;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  bool isCompleted;

  @HiveField(11)
  String? notes;

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.currentSavings = 0.0,
    required this.monthlySavingsPlan,
    required this.deadline,
    this.priority = 'Medium',
    required this.category,
    this.imageUrl,
    required this.createdAt,
    this.isCompleted = false,
    this.notes,
  });

  double get remainingAmount => targetAmount - currentSavings;
  double get progressPercentage => (currentSavings / targetAmount * 100).clamp(0, 100);
  int get remainingDays => deadline.difference(DateTime.now()).inDays;
  double get dailySavingsNeeded {
    final days = remainingDays;
    return days > 0 ? remainingAmount / days : 0;
  }

  Goal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentSavings,
    double? monthlySavingsPlan,
    DateTime? deadline,
    String? priority,
    String? category,
    String? imageUrl,
    DateTime? createdAt,
    bool? isCompleted,
    String? notes,
  }) {
    return Goal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentSavings: currentSavings ?? this.currentSavings,
      monthlySavingsPlan: monthlySavingsPlan ?? this.monthlySavingsPlan,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
    );
  }
}

class GoalCategory {
  final String name;
  final String icon;
  final String recommendation;

  GoalCategory({
    required this.name,
    required this.icon,
    required this.recommendation,
  });
}

final List<GoalCategory> goalCategories = [
  GoalCategory(name: 'Phone', icon: 'smartphone', recommendation: 'Save ₱150/day. Reduce food and entertainment spending.'),
  GoalCategory(name: 'Laptop', icon: 'laptop', recommendation: 'Save ₱300/day. Consider freelance income.'),
  GoalCategory(name: 'Computer', icon: 'computer', recommendation: 'Save ₱500/day. Plan for 3-6 months.'),
  GoalCategory(name: 'Tablet', icon: 'tablet', recommendation: 'Save ₱100/day. Cut subscription costs.'),
  GoalCategory(name: 'Camera', icon: 'camera_alt', recommendation: 'Save ₱200/day. Sell unused gear.'),
  GoalCategory(name: 'Motorcycle', icon: 'two_wheeler', recommendation: 'Save ₱400/day. Reduce transport costs.'),
  GoalCategory(name: 'Vacation', icon: 'beach_access', recommendation: 'Save ₱250/day. Book early for discounts.'),
  GoalCategory(name: 'House', icon: 'home', recommendation: 'Save ₱1,000/day. Long-term planning essential.'),
  GoalCategory(name: 'Car', icon: 'directions_car', recommendation: 'Save ₱800/day. Consider auto loan options.'),
  GoalCategory(name: 'Other', icon: 'stars', recommendation: 'Set realistic daily savings targets.'),
];

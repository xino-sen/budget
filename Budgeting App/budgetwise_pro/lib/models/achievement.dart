import 'package:hive/hive.dart';

part 'achievement.g.dart';

@HiveType(typeId: 6)
class Achievement extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String icon;

  @HiveField(4)
  int color;

  @HiveField(5)
  bool isUnlocked;

  @HiveField(6)
  DateTime? unlockedAt;

  @HiveField(7)
  int progress;

  @HiveField(8)
  int target;

  @HiveField(9)
  String requirement;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progress = 0,
    required this.target,
    required this.requirement,
  });

  double get progressPercentage => (progress / target * 100).clamp(0, 100);

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? color,
    bool? isUnlocked,
    DateTime? unlockedAt,
    int? progress,
    int? target,
    String? requirement,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
      target: target ?? this.target,
      requirement: requirement ?? this.requirement,
    );
  }
}

final List<Achievement> defaultAchievements = [
  Achievement(
    id: 'first_goal',
    title: 'First Goal',
    description: 'Create your first savings goal',
    icon: 'flag',
    color: 0xFF3B82F6,
    target: 1,
    requirement: 'goals_created',
  ),
  Achievement(
    id: 'savings_10k',
    title: 'Saver',
    description: 'Save ₱10,000 in total',
    icon: 'savings',
    color: 0xFF00B894,
    target: 10000,
    requirement: 'total_savings',
  ),
  Achievement(
    id: 'streak_30',
    title: '30-Day Streak',
    description: 'Stay within budget for 30 days',
    icon: 'local_fire_department',
    color: 0xFFF59E0B,
    target: 30,
    requirement: 'budget_streak',
  ),
  Achievement(
    id: 'transactions_100',
    title: 'Active Tracker',
    description: 'Log 100 transactions',
    icon: 'receipt_long',
    color: 0xFF8B5CF6,
    target: 100,
    requirement: 'transactions_logged',
  ),
  Achievement(
    id: 'budget_master',
    title: 'Budget Master',
    description: 'Stay under budget for 3 months straight',
    icon: 'military_tech',
    color: 0xFFEF4444,
    target: 3,
    requirement: 'months_under_budget',
  ),
  Achievement(
    id: 'goal_completed',
    title: 'Goal Crusher',
    description: 'Complete your first savings goal',
    icon: 'emoji_events',
    color: 0xFFFF6B6B,
    target: 1,
    requirement: 'goals_completed',
  ),
  Achievement(
    id: 'discipline_badge',
    title: 'Disciplined',
    description: 'Track expenses daily for 14 days',
    icon: 'self_improvement',
    color: 0xFF10B981,
    target: 14,
    requirement: 'daily_tracking_streak',
  ),
  Achievement(
    id: 'big_saver',
    title: 'Big Saver',
    description: 'Save ₱50,000 in total',
    icon: 'account_balance',
    color: 0xFFEC4899,
    target: 50000,
    requirement: 'total_savings',
  ),
];

import 'package:hive/hive.dart';

part 'notification.g.dart';

@HiveType(typeId: 5)
class AppNotification extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String message;

  @HiveField(3)
  String type;

  @HiveField(4)
  bool isRead;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  String? relatedId;

  @HiveField(7)
  String? actionType;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.relatedId,
    this.actionType,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    String? relatedId,
    String? actionType,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      relatedId: relatedId ?? this.relatedId,
      actionType: actionType ?? this.actionType,
    );
  }
}

enum NotificationType {
  budgetAlert,
  savingsMilestone,
  goalProgress,
  dailyReminder,
  weeklySummary,
  billReminder,
  achievement,
  overspending,
  general,
}

class NotificationTemplate {
  final String title;
  final String message;
  final String type;

  NotificationTemplate({
    required this.title,
    required this.message,
    required this.type,
  });
}

List<NotificationTemplate> sampleNotifications = [
  NotificationTemplate(
    title: 'Budget Alert!',
    message: 'You\'ve spent 90% of your Food Budget. Slow down on dining out!',
    type: 'budgetAlert',
  ),
  NotificationTemplate(
    title: 'Great Savings!',
    message: 'Awesome! You saved ₱2,000 this week. Keep it up!',
    type: 'savingsMilestone',
  ),
  NotificationTemplate(
    title: 'Goal Progress',
    message: 'You\'re only ₱8,500 away from buying your Gaming Laptop!',
    type: 'goalProgress',
  ),
  NotificationTemplate(
    title: 'Daily Reminder',
    message: 'Reminder: Save ₱350 today to stay on track with your goals.',
    type: 'dailyReminder',
  ),
  NotificationTemplate(
    title: 'Budget Exceeded',
    message: 'Monthly budget for Entertainment has been exceeded.',
    type: 'overspending',
  ),
  NotificationTemplate(
    title: 'Milestone Reached!',
    message: 'Congratulations! You\'ve reached 50% of your savings goal!',
    type: 'achievement',
  ),
  NotificationTemplate(
    title: 'Bill Due Tomorrow',
    message: 'Your electricity bill is due tomorrow. Don\'t forget to pay!',
    type: 'billReminder',
  ),
  NotificationTemplate(
    title: 'Weekly Summary',
    message: 'You spent ₱3,500 this week. That\'s 15% less than last week!',
    type: 'weeklySummary',
  ),
];

import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/budget.dart';
import '../models/wallet.dart';
import '../models/notification.dart';
import '../models/achievement.dart';

class StorageService {
  static const String userBox = 'users';
  static const String transactionBox = 'transactions';
  static const String goalBox = 'goals';
  static const String budgetBox = 'budgets';
  static const String walletBox = 'wallets';
  static const String notificationBox = 'notifications';
  static const String achievementBox = 'achievements';
  static const String settingsBox = 'settings';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(GoalAdapter());
    Hive.registerAdapter(BudgetAdapter());
    Hive.registerAdapter(WalletAdapter());
    Hive.registerAdapter(AppNotificationAdapter());
    Hive.registerAdapter(AchievementAdapter());

    await Hive.openBox<User>(userBox);
    await Hive.openBox<Transaction>(transactionBox);
    await Hive.openBox<Goal>(goalBox);
    await Hive.openBox<Budget>(budgetBox);
    await Hive.openBox<Wallet>(walletBox);
    await Hive.openBox<AppNotification>(notificationBox);
    await Hive.openBox<Achievement>(achievementBox);
    await Hive.openBox(settingsBox);
  }

  // User Operations
  static Future<void> saveUser(User user) async {
    final box = Hive.box<User>(userBox);
    await box.put(user.id, user);
  }

  static User? getUser(String id) {
    final box = Hive.box<User>(userBox);
    return box.get(id);
  }

  static List<User> getAllUsers() {
    final box = Hive.box<User>(userBox);
    return box.values.toList();
  }

  static User? getCurrentUser() {
    final box = Hive.box<User>(userBox);
    if (box.isEmpty) return null;
    return box.values.first;
  }

  static Future<void> deleteUser(String id) async {
    final box = Hive.box<User>(userBox);
    await box.delete(id);
  }

  // Transaction Operations
  static Future<void> saveTransaction(Transaction transaction) async {
    final box = Hive.box<Transaction>(transactionBox);
    await box.put(transaction.id, transaction);
  }

  static Transaction? getTransaction(String id) {
    final box = Hive.box<Transaction>(transactionBox);
    return box.get(id);
  }

  static List<Transaction> getAllTransactions() {
    final box = Hive.box<Transaction>(transactionBox);
    return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  static Future<void> deleteTransaction(String id) async {
    final box = Hive.box<Transaction>(transactionBox);
    await box.delete(id);
  }

  static List<Transaction> getTransactionsByCategory(String category) {
    return getAllTransactions()
        .where((t) => t.category == category)
        .toList();
  }

  static List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return getAllTransactions()
        .where((t) => t.date.isAfter(start) && t.date.isBefore(end))
        .toList();
  }

  static List<Transaction> getTransactionsByWallet(String walletId) {
    return getAllTransactions()
        .where((t) => t.walletId == walletId)
        .toList();
  }

  static double getTotalExpenses() {
    return getAllTransactions()
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  static double getTotalIncome() {
    return getAllTransactions()
        .where((t) => !t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  static double getMonthlyExpenses(int month, int year) {
    return getAllTransactions()
        .where((t) => 
            t.isExpense && 
            t.date.month == month && 
            t.date.year == year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  static double getMonthlyIncome(int month, int year) {
    return getAllTransactions()
        .where((t) => 
            !t.isExpense && 
            t.date.month == month && 
            t.date.year == year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Goal Operations
  static Future<void> saveGoal(Goal goal) async {
    final box = Hive.box<Goal>(goalBox);
    await box.put(goal.id, goal);
  }

  static List<Goal> getAllGoals() {
    final box = Hive.box<Goal>(goalBox);
    return box.values.toList();
  }

  static Future<void> deleteGoal(String id) async {
    final box = Hive.box<Goal>(goalBox);
    await box.delete(id);
  }

  static double getTotalSavings() {
    return getAllGoals()
        .fold(0.0, (sum, g) => sum + g.currentSavings);
  }

  // Budget Operations
  static Future<void> saveBudget(Budget budget) async {
    final box = Hive.box<Budget>(budgetBox);
    await box.put(budget.id, budget);
  }

  static List<Budget> getAllBudgets() {
    final box = Hive.box<Budget>(budgetBox);
    return box.values.toList();
  }

  static List<Budget> getBudgetsForMonth(String month, int year) {
    return getAllBudgets()
        .where((b) => b.month == month && b.year == year)
        .toList();
  }

  static Future<void> deleteBudget(String id) async {
    final box = Hive.box<Budget>(budgetBox);
    await box.delete(id);
  }

  // Wallet Operations
  static Future<void> saveWallet(Wallet wallet) async {
    final box = Hive.box<Wallet>(walletBox);
    await box.put(wallet.id, wallet);
  }

  static List<Wallet> getAllWallets() {
    final box = Hive.box<Wallet>(walletBox);
    return box.values.toList();
  }

  static Future<void> deleteWallet(String id) async {
    final box = Hive.box<Wallet>(walletBox);
    await box.delete(id);
  }

  // Notification Operations
  static Future<void> saveNotification(AppNotification notification) async {
    final box = Hive.box<AppNotification>(notificationBox);
    await box.put(notification.id, notification);
  }

  static List<AppNotification> getAllNotifications() {
    final box = Hive.box<AppNotification>(notificationBox);
    return box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static int getUnreadNotificationCount() {
    return getAllNotifications().where((n) => !n.isRead).length;
  }

  static Future<void> markNotificationAsRead(String id) async {
    final box = Hive.box<AppNotification>(notificationBox);
    final notification = box.get(id);
    if (notification != null) {
      notification.isRead = true;
      await notification.save();
    }
  }

  static Future<void> markAllNotificationsAsRead() async {
    final box = Hive.box<AppNotification>(notificationBox);
    for (var notification in box.values) {
      notification.isRead = true;
      await notification.save();
    }
  }

  static Future<void> deleteNotification(String id) async {
    final box = Hive.box<AppNotification>(notificationBox);
    await box.delete(id);
  }

  // Achievement Operations
  static Future<void> saveAchievement(Achievement achievement) async {
    final box = Hive.box<Achievement>(achievementBox);
    await box.put(achievement.id, achievement);
  }

  static List<Achievement> getAllAchievements() {
    final box = Hive.box<Achievement>(achievementBox);
    return box.values.toList();
  }

  static Future<void> initializeAchievements() async {
    final box = Hive.box<Achievement>(achievementBox);
    if (box.isEmpty) {
      for (var achievement in defaultAchievements) {
        await box.put(achievement.id, achievement);
      }
    }
  }

  // Settings Operations
  static Future<void> setSetting(String key, dynamic value) async {
    final box = Hive.box(settingsBox);
    await box.put(key, value);
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    final box = Hive.box(settingsBox);
    return box.get(key, defaultValue: defaultValue);
  }

  // Clear All Data
  static Future<void> clearAllData() async {
    await Hive.box<User>(userBox).clear();
    await Hive.box<Transaction>(transactionBox).clear();
    await Hive.box<Goal>(goalBox).clear();
    await Hive.box<Budget>(budgetBox).clear();
    await Hive.box<Wallet>(walletBox).clear();
    await Hive.box<AppNotification>(notificationBox).clear();
    await Hive.box<Achievement>(achievementBox).clear();
    await Hive.box(settingsBox).clear();
  }
}

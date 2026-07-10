import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/budget.dart';
import '../models/wallet.dart';
import '../models/notification.dart';
import '../models/achievement.dart';
import '../services/storage_service.dart';

// UUID Generator
const _uuid = Uuid();

// Auth State
final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<User?> {
  AuthNotifier() : super(null) {
    _loadUser();
  }

  void _loadUser() {
    final user = StorageService.getCurrentUser();
    state = user;
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final user = User(
        id: _uuid.v4(),
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        createdAt: DateTime.now(),
      );
      await StorageService.saveUser(user);
      state = user;
      await _initializeDefaultData();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final users = StorageService.getAllUsers();
      for (var user in users) {
        if (user.email == email && user.password == password) {
          final updatedUser = user.copyWith(lastLogin: DateTime.now());
          await StorageService.saveUser(updatedUser);
          state = updatedUser;
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> loginAsGuest() async {
    final user = User(
      id: 'guest',
      fullName: 'Guest User',
      email: 'guest@budgetwise.app',
      phoneNumber: '',
      password: '',
      createdAt: DateTime.now(),
    );
    state = user;
    await _initializeDefaultData();
  }

  Future<void> logout() async {
    state = null;
  }

  Future<void> updateUser(User updatedUser) async {
    await StorageService.saveUser(updatedUser);
    state = updatedUser;
  }

  Future<void> _initializeDefaultData() async {
    await StorageService.initializeAchievements();
    
    // Create default wallets if none exist
    final wallets = StorageService.getAllWallets();
    if (wallets.isEmpty) {
      await StorageService.saveWallet(Wallet(
        id: _uuid.v4(),
        name: 'Cash',
        type: 'Cash',
        balance: 15000,
        color: 0xFF00B894,
        icon: 'payments',
        isDefault: true,
        createdAt: DateTime.now(),
      ));
      await StorageService.saveWallet(Wallet(
        id: _uuid.v4(),
        name: 'GCash',
        type: 'GCash',
        balance: 8500,
        color: 0xFF3B82F6,
        icon: 'account_balance_wallet',
        createdAt: DateTime.now(),
      ));
      await StorageService.saveWallet(Wallet(
        id: _uuid.v4(),
        name: 'Bank Account',
        type: 'Bank Account',
        balance: 45000,
        color: 0xFFF59E0B,
        icon: 'account_balance',
        createdAt: DateTime.now(),
      ));
    }
  }
}

// Transaction Provider
final transactionProvider = StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
  return TransactionNotifier();
});

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  TransactionNotifier() : super([]) {
    _loadTransactions();
  }

  void _loadTransactions() {
    state = StorageService.getAllTransactions();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await StorageService.saveTransaction(transaction);
    _loadTransactions();
    _checkAchievements();
  }

  Future<void> deleteTransaction(String id) async {
    await StorageService.deleteTransaction(id);
    _loadTransactions();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await StorageService.saveTransaction(transaction);
    _loadTransactions();
  }

  void _checkAchievements() {
    final allTransactions = StorageService.getAllTransactions();
    final achievements = StorageService.getAllAchievements();
    
    for (var achievement in achievements) {
      if (achievement.isUnlocked) continue;
      
      switch (achievement.requirement) {
        case 'transactions_logged':
          if (allTransactions.length >= achievement.target) {
            final updated = achievement.copyWith(
              isUnlocked: true,
              unlockedAt: DateTime.now(),
              progress: achievement.target,
            );
            StorageService.saveAchievement(updated);
          } else {
            final updated = achievement.copyWith(
              progress: allTransactions.length,
            );
            StorageService.saveAchievement(updated);
          }
          break;
      }
    }
  }

  double get totalIncome {
    return state.where((t) => !t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return state.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
  }

  double get balance => totalIncome - totalExpenses;

  List<Transaction> getRecentTransactions(int limit) {
    return state.take(limit).toList();
  }

  List<Transaction> getByCategory(String category) {
    return state.where((t) => t.category == category).toList();
  }

  List<Transaction> getByWallet(String walletId) {
    return state.where((t) => t.walletId == walletId).toList();
  }

  Map<String, double> getCategoryTotals() {
    final Map<String, double> totals = {};
    for (var t in state.where((t) => t.isExpense)) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    return totals;
  }
}

// Goal Provider
final goalProvider = StateNotifierProvider<GoalNotifier, List<Goal>>((ref) {
  return GoalNotifier();
});

class GoalNotifier extends StateNotifier<List<Goal>> {
  GoalNotifier() : super([]) {
    _loadGoals();
  }

  void _loadGoals() {
    state = StorageService.getAllGoals();
  }

  Future<void> addGoal(Goal goal) async {
    await StorageService.saveGoal(goal);
    _loadGoals();
    _checkAchievements();
  }

  Future<void> updateGoal(Goal goal) async {
    await StorageService.saveGoal(goal);
    _loadGoals();
  }

  Future<void> deleteGoal(String id) async {
    await StorageService.deleteGoal(id);
    _loadGoals();
  }

  Future<void> addSavings(String goalId, double amount) async {
    final goal = StorageService.getAllGoals().firstWhere((g) => g.id == goalId);
    final updated = goal.copyWith(
      currentSavings: goal.currentSavings + amount,
      isCompleted: goal.currentSavings + amount >= goal.targetAmount,
    );
    await StorageService.saveGoal(updated);
    _loadGoals();
    _checkAchievements();
  }

  void _checkAchievements() {
    final goals = StorageService.getAllGoals();
    final achievements = StorageService.getAllAchievements();
    
    for (var achievement in achievements) {
      if (achievement.isUnlocked) continue;
      
      switch (achievement.requirement) {
        case 'goals_created':
          if (goals.length >= achievement.target) {
            final updated = achievement.copyWith(
              isUnlocked: true,
              unlockedAt: DateTime.now(),
              progress: achievement.target,
            );
            StorageService.saveAchievement(updated);
          } else {
            final updated = achievement.copyWith(progress: goals.length);
            StorageService.saveAchievement(updated);
          }
          break;
        case 'goals_completed':
          final completed = goals.where((g) => g.isCompleted).length;
          if (completed >= achievement.target) {
            final updated = achievement.copyWith(
              isUnlocked: true,
              unlockedAt: DateTime.now(),
              progress: achievement.target,
            );
            StorageService.saveAchievement(updated);
          } else {
            final updated = achievement.copyWith(progress: completed);
            StorageService.saveAchievement(updated);
          }
          break;
        case 'total_savings':
          final totalSavings = goals.fold(0.0, (sum, g) => sum + g.currentSavings);
          if (totalSavings >= achievement.target) {
            final updated = achievement.copyWith(
              isUnlocked: true,
              unlockedAt: DateTime.now(),
              progress: achievement.target,
            );
            StorageService.saveAchievement(updated);
          } else {
            final updated = achievement.copyWith(progress: totalSavings.toInt());
            StorageService.saveAchievement(updated);
          }
          break;
      }
    }
  }

  double get totalSavings {
    return state.fold(0.0, (sum, g) => sum + g.currentSavings);
  }
}

// Budget Provider
final budgetProvider = StateNotifierProvider<BudgetNotifier, List<Budget>>((ref) {
  return BudgetNotifier();
});

class BudgetNotifier extends StateNotifier<List<Budget>> {
  BudgetNotifier() : super([]) {
    _loadBudgets();
  }

  void _loadBudgets() {
    state = StorageService.getAllBudgets();
  }

  Future<void> addBudget(Budget budget) async {
    await StorageService.saveBudget(budget);
    _loadBudgets();
  }

  Future<void> updateBudget(Budget budget) async {
    await StorageService.saveBudget(budget);
    _loadBudgets();
  }

  Future<void> deleteBudget(String id) async {
    await StorageService.deleteBudget(id);
    _loadBudgets();
  }

  Future<void> addSpending(String budgetId, double amount) async {
    final budget = state.firstWhere((b) => b.id == budgetId);
    final updated = budget.copyWith(spent: budget.spent + amount);
    await StorageService.saveBudget(updated);
    _loadBudgets();
  }

  List<Budget> getByMonth(String month, int year) {
    return state.where((b) => b.month == month && b.year == year).toList();
  }

  double get totalBudget {
    return state.fold(0.0, (sum, b) => sum + b.limit);
  }

  double get totalSpent {
    return state.fold(0.0, (sum, b) => sum + b.spent);
  }
}

// Wallet Provider
final walletProvider = StateNotifierProvider<WalletNotifier, List<Wallet>>((ref) {
  return WalletNotifier();
});

class WalletNotifier extends StateNotifier<List<Wallet>> {
  WalletNotifier() : super([]) {
    _loadWallets();
  }

  void _loadWallets() {
    state = StorageService.getAllWallets();
  }

  Future<void> addWallet(Wallet wallet) async {
    await StorageService.saveWallet(wallet);
    _loadWallets();
  }

  Future<void> updateWallet(Wallet wallet) async {
    await StorageService.saveWallet(wallet);
    _loadWallets();
  }

  Future<void> deleteWallet(String id) async {
    await StorageService.deleteWallet(id);
    _loadWallets();
  }

  double get totalBalance {
    return state.fold(0.0, (sum, w) => sum + w.balance);
  }
}

// Notification Provider
final notificationProvider = StateNotifierProvider<NotificationNotifier, List<AppNotification>>((ref) {
  return NotificationNotifier();
});

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  NotificationNotifier() : super([]) {
    _loadNotifications();
  }

  void _loadNotifications() {
    state = StorageService.getAllNotifications();
  }

  Future<void> addNotification(AppNotification notification) async {
    await StorageService.saveNotification(notification);
    _loadNotifications();
  }

  Future<void> markAsRead(String id) async {
    await StorageService.markNotificationAsRead(id);
    _loadNotifications();
  }

  Future<void> markAllAsRead() async {
    await StorageService.markAllNotificationsAsRead();
    _loadNotifications();
  }

  Future<void> deleteNotification(String id) async {
    await StorageService.deleteNotification(id);
    _loadNotifications();
  }

  int get unreadCount {
    return state.where((n) => !n.isRead).length;
  }
}

// Achievement Provider
final achievementProvider = StateNotifierProvider<AchievementNotifier, List<Achievement>>((ref) {
  return AchievementNotifier();
});

class AchievementNotifier extends StateNotifier<List<Achievement>> {
  AchievementNotifier() : super([]) {
    _loadAchievements();
  }

  void _loadAchievements() {
    state = StorageService.getAllAchievements();
  }

  void refresh() {
    _loadAchievements();
  }

  int get unlockedCount {
    return state.where((a) => a.isUnlocked).length;
  }
}

// Theme Provider
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  void _loadTheme() {
    final isDark = StorageService.getSetting('isDarkMode', defaultValue: false);
    if (isDark != null && isDark is bool) {
      state = isDark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  Future<void> toggleTheme() async {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await StorageService.setSetting('isDarkMode', state == ThemeMode.dark);
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await StorageService.setSetting('isDarkMode', mode == ThemeMode.dark);
  }
}

// Currency Provider
final currencyProvider = StateNotifierProvider<CurrencyNotifier, String>((ref) {
  return CurrencyNotifier();
});

class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super('₱') {
    _loadCurrency();
  }

  void _loadCurrency() {
    final currency = StorageService.getSetting('currency', defaultValue: '₱');
    if (currency != null) {
      state = currency.toString();
    }
  }

  Future<void> setCurrency(String currency) async {
    state = currency;
    await StorageService.setSetting('currency', currency);
  }
}

// Navigation Provider
final navigationProvider = StateProvider<int>((ref) => 0);

// Search Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Selected Date Provider
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Selected Month/Year Provider
final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Loading Provider
final loadingProvider = StateProvider<bool>((ref) => false);



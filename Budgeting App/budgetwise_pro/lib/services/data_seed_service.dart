import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../models/goal.dart';
import '../models/budget.dart';
import '../models/wallet.dart';
import '../models/notification.dart';
import 'storage_service.dart';

class DataSeedService {
  static const String _hasSeededKey = 'has_seeded_data';
  static const _uuid = Uuid();

  static Future<void> seedSampleData() async {
    final hasSeeded = StorageService.getSetting(_hasSeededKey, defaultValue: false);
    if (hasSeeded == true) return;

    // Create sample wallets
    final wallet1Id = _uuid.v4();
    final wallet2Id = _uuid.v4();
    final wallet3Id = _uuid.v4();

    await StorageService.saveWallet(Wallet(
      id: wallet1Id,
      name: 'Cash',
      type: 'Cash',
      balance: 12500,
      color: 0xFF00B894,
      icon: 'payments',
      isDefault: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ));

    await StorageService.saveWallet(Wallet(
      id: wallet2Id,
      name: 'GCash',
      type: 'GCash',
      balance: 8750,
      color: 0xFF3B82F6,
      icon: 'account_balance_wallet',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ));

    await StorageService.saveWallet(Wallet(
      id: wallet3Id,
      name: 'BPI Savings',
      type: 'Bank Account',
      balance: 45000,
      color: 0xFFF59E0B,
      icon: 'account_balance',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ));

    // Create sample transactions
    final now = DateTime.now();
    final sampleTransactions = [
      Transaction(
        id: _uuid.v4(),
        title: 'Weekly Grocery',
        amount: 3250.50,
        isExpense: true,
        category: 'Food',
        date: now.subtract(const Duration(days: 1)),
        paymentMethod: 'GCash',
        walletId: wallet2Id,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Grab Ride to Work',
        amount: 185.00,
        isExpense: true,
        category: 'Transportation',
        date: now.subtract(const Duration(days: 1)),
        paymentMethod: 'GCash',
        walletId: wallet2Id,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Netflix Subscription',
        amount: 549.00,
        isExpense: true,
        category: 'Subscriptions',
        date: now.subtract(const Duration(days: 2)),
        paymentMethod: 'Credit Card',
        walletId: wallet3Id,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Monthly Salary',
        amount: 35000.00,
        isExpense: false,
        category: 'Salary',
        date: now.subtract(const Duration(days: 3)),
        paymentMethod: 'Bank Transfer',
        walletId: wallet3Id,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Jollibee Lunch',
        amount: 245.00,
        isExpense: true,
        category: 'Food',
        date: now.subtract(const Duration(days: 3)),
        paymentMethod: 'Cash',
        walletId: wallet1Id,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Mobile Load',
        amount: 500.00,
        isExpense: true,
        category: 'Bills',
        date: now.subtract(const Duration(days: 4)),
        paymentMethod: 'GCash',
        walletId: wallet2Id,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Shopee Shopping',
        amount: 1250.00,
        isExpense: true,
        category: 'Shopping',
        date: now.subtract(const Duration(days: 5)),
        paymentMethod: 'GCash',
        walletId: wallet2Id,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Freelance Project',
        amount: 15000.00,
        isExpense: false,
        category: 'Freelance',
        date: now.subtract(const Duration(days: 7)),
        paymentMethod: 'Bank Transfer',
        walletId: wallet3Id,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Movie Night',
        amount: 450.00,
        isExpense: true,
        category: 'Entertainment',
        date: now.subtract(const Duration(days: 8)),
        paymentMethod: 'Cash',
        walletId: wallet1Id,
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      Transaction(
        id: _uuid.v4(),
        title: 'Electric Bill',
        amount: 2800.00,
        isExpense: true,
        category: 'Bills',
        date: now.subtract(const Duration(days: 10)),
        paymentMethod: 'GCash',
        walletId: wallet2Id,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ];

    for (var transaction in sampleTransactions) {
      await StorageService.saveTransaction(transaction);
    }

    // Create sample goals
    await StorageService.saveGoal(Goal(
      id: _uuid.v4(),
      name: 'iPhone 15 Pro',
      targetAmount: 75000,
      currentSavings: 22500,
      monthlySavingsPlan: 8000,
      deadline: now.add(const Duration(days: 200)),
      priority: 'High',
      category: 'Phone',
      createdAt: now.subtract(const Duration(days: 30)),
    ));

    await StorageService.saveGoal(Goal(
      id: _uuid.v4(),
      name: 'Gaming Laptop',
      targetAmount: 75000,
      currentSavings: 18500,
      monthlySavingsPlan: 8000,
      deadline: now.add(const Duration(days: 300)),
      priority: 'High',
      category: 'Laptop',
      createdAt: now.subtract(const Duration(days: 20)),
    ));

    await StorageService.saveGoal(Goal(
      id: _uuid.v4(),
      name: 'Boracay Vacation',
      targetAmount: 30000,
      currentSavings: 12000,
      monthlySavingsPlan: 4000,
      deadline: now.add(const Duration(days: 150)),
      priority: 'Medium',
      category: 'Vacation',
      createdAt: now.subtract(const Duration(days: 15)),
    ));

    // Create sample budgets
    final monthName = _getMonthName(now.month);
    await StorageService.saveBudget(Budget(
      id: _uuid.v4(),
      category: 'Food',
      limit: 10000,
      spent: 6750,
      month: monthName,
      year: now.year,
      icon: 'restaurant',
      color: 0xFFFF6B6B,
      createdAt: now,
    ));

    await StorageService.saveBudget(Budget(
      id: _uuid.v4(),
      category: 'Transportation',
      limit: 4000,
      spent: 2100,
      month: monthName,
      year: now.year,
      icon: 'directions_car',
      color: 0xFF3B82F6,
      createdAt: now,
    ));

    await StorageService.saveBudget(Budget(
      id: _uuid.v4(),
      category: 'Bills',
      limit: 8000,
      spent: 5849,
      month: monthName,
      year: now.year,
      icon: 'receipt',
      color: 0xFFF59E0B,
      createdAt: now,
    ));

    await StorageService.saveBudget(Budget(
      id: _uuid.v4(),
      category: 'Shopping',
      limit: 3000,
      spent: 1250,
      month: monthName,
      year: now.year,
      icon: 'shopping_bag',
      color: 0xFF8B5CF6,
      createdAt: now,
    ));

    await StorageService.saveBudget(Budget(
      id: _uuid.v4(),
      category: 'Entertainment',
      limit: 2500,
      spent: 999,
      month: monthName,
      year: now.year,
      icon: 'movie',
      color: 0xFFEC4899,
      createdAt: now,
    ));

    await StorageService.saveBudget(Budget(
      id: _uuid.v4(),
      category: 'Savings',
      limit: 7000,
      spent: 4000,
      month: monthName,
      year: now.year,
      icon: 'savings',
      color: 0xFF00B894,
      createdAt: now,
    ));

    // Create sample notifications
    await StorageService.saveNotification(AppNotification(
      id: _uuid.v4(),
      title: 'Budget Alert!',
      message: 'You\'ve spent 67% of your Food Budget this month.',
      type: 'budgetAlert',
      createdAt: now.subtract(const Duration(hours: 2)),
    ));

    await StorageService.saveNotification(AppNotification(
      id: _uuid.v4(),
      title: 'Goal Progress!',
      message: 'You\'re 30% closer to your iPhone 15 Pro goal! Keep saving!',
      type: 'goalProgress',
      createdAt: now.subtract(const Duration(hours: 5)),
    ));

    await StorageService.saveNotification(AppNotification(
      id: _uuid.v4(),
      title: 'Weekly Summary',
      message: 'You spent ₱3,250 this week on Food. That\'s within your budget!',
      type: 'weeklySummary',
      createdAt: now.subtract(const Duration(days: 1)),
    ));

    await StorageService.saveNotification(AppNotification(
      id: _uuid.v4(),
      title: 'Savings Reminder',
      message: 'Don\'t forget to save ₱350 today to stay on track with your goals!',
      type: 'dailyReminder',
      createdAt: now.subtract(const Duration(hours: 12)),
    ));

    // Mark as seeded
    await StorageService.setSetting(_hasSeededKey, true);
  }

  static String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../utils/theme.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_progress.dart';
import '../../widgets/charts.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_item.dart';
import '../expense/expense_screen.dart';
import '../goals/goals_screen.dart';
import '../budget/budget_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transactions = ref.watch(transactionProvider);
    final goals = ref.watch(goalProvider);
    final budgets = ref.watch(budgetProvider);
    final wallets = ref.watch(walletProvider);
    final currency = ref.watch(currencyProvider);

    final totalBalance = wallets.fold(0.0, (sum, w) => sum + w.balance);
    final totalIncome = transactions.where((t) => !t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
    final totalExpenses = transactions.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
    final totalSavings = goals.fold(0.0, (sum, g) => sum + g.currentSavings);

    final now = DateTime.now();
    final monthlyIncome = transactions
        .where((t) => !t.isExpense && t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
    final monthlyExpenses = transactions
        .where((t) => t.isExpense && t.date.month == now.month && t.date.year == now.month)
        .fold(0.0, (sum, t) => sum + t.amount);

    // Spending by category data
    final categoryTotals = <String, double>{};
    for (var t in transactions.where((t) => t.isExpense)) {
      categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final chartColors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.danger,
      AppColors.success,
      AppColors.info,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark 
                      ? [AppColors.darkSurface, AppColors.darkBackground]
                      : [AppColors.primary.withOpacity(0.15), AppColors.lightBackground],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good ${getGreeting()},',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDark ? AppColors.gray400 : AppColors.gray500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ref.watch(authProvider)?.fullName ?? 'Guest',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkCard : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.notifications_outlined),
                              ),
                              if (ref.watch(notificationProvider).where((n) => !n.isRead).isNotEmpty)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: AppColors.danger,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Total Balance Card
                      GradientCard(
                        colors: const [AppColors.primary, AppColors.primaryLight],
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Balance',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$currency${_formatAmount(totalBalance)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildBalanceStat(
                                    Icons.arrow_upward,
                                    'Income',
                                    monthlyIncome,
                                    Colors.white70,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _buildBalanceStat(
                                    Icons.arrow_downward,
                                    'Expenses',
                                    monthlyExpenses,
                                    Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Summary Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Monthly In',
                      amount: '$currency${_formatAmount(monthlyIncome)}',
                      icon: Icons.trending_up,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryCard(
                      title: 'Monthly Out',
                      amount: '$currency${_formatAmount(monthlyExpenses)}',
                      icon: Icons.trending_down,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Savings',
                      amount: '$currency${_formatAmount(totalSavings)}',
                      icon: Icons.savings,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryCard(
                      title: 'Remaining',
                      amount: '$currency${_formatAmount(monthlyIncome - monthlyExpenses)}',
                      icon: Icons.account_balance_wallet,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Quick Actions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      QuickActionButton(
                        label: 'Add Expense',
                        icon: Icons.remove_circle_outline,
                        color: AppColors.danger,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                        ),
                      ),
                      QuickActionButton(
                        label: 'Add Income',
                        icon: Icons.add_circle_outline,
                        color: AppColors.success,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
                        ),
                      ),
                      QuickActionButton(
                        label: 'New Goal',
                        icon: Icons.flag,
                        color: AppColors.secondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GoalsScreen()),
                        ),
                      ),
                      QuickActionButton(
                        label: 'Budget',
                        icon: Icons.pie_chart_outline,
                        color: AppColors.accent,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BudgetScreen()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Spending Chart
          if (sortedCategories.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Spending by Category',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SpendingPieChart(
                        data: Map.fromEntries(sortedCategories.take(6)),
                        colors: chartColors,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Recent Goals
          if (goals.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Active Goals',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ref.read(navigationProvider.notifier).state = 2;
                          },
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...goals.take(2).map((goal) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GoalProgressCard(
                        name: goal.name,
                        targetAmount: goal.targetAmount,
                        currentSavings: goal.currentSavings,
                        deadline: goal.deadline,
                        category: goal.category,
                        color: Color(chartColors[goals.indexOf(goal) % chartColors.length].value),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          // Recent Transactions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(navigationProvider.notifier).state = 1;
                        },
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (transactions.isEmpty)
                    const EmptyState(
                      title: 'No transactions yet',
                      subtitle: 'Start tracking your income and expenses',
                      icon: Icons.receipt_long_outlined,
                    )
                  else
                    ...transactions.take(5).map((t) => TransactionItem(
                      transaction: t,
                      onDelete: () {
                        ref.read(transactionProvider.notifier).deleteTransaction(t.id);
                      },
                    )),
                ],
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 30)),
        ],
      ),
    );
  }

  Widget _buildBalanceStat(IconData icon, String label, double amount, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
              ),
            ),
            Text(
              '₱${_formatAmount(amount)}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  String _formatAmount(double amount) {
    if (amount.abs() >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount.abs() >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../utils/theme.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/charts.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transactions = ref.watch(transactionProvider);
    final goals = ref.watch(goalProvider);
    final currency = ref.watch(currencyProvider);

    // Calculate monthly data for charts
    final now = DateTime.now();
    final List<String> monthLabels = [];
    final List<double> monthlyIncome = [];
    final List<double> monthlyExpenses = [];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      monthLabels.add(DateFormat('MMM').format(month));
      monthlyIncome.add(
        transactions
            .where((t) => !t.isExpense && t.date.month == month.month && t.date.year == month.year)
            .fold(0.0, (sum, t) => sum + t.amount),
      );
      monthlyExpenses.add(
        transactions
            .where((t) => t.isExpense && t.date.month == month.month && t.date.year == month.year)
            .fold(0.0, (sum, t) => sum + t.amount),
      );
    }

    // Category spending data
    final categoryTotals = <String, double>{};
    for (var t in transactions.where((t) => t.isExpense)) {
      categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
    }
    final sortedCategories = categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final chartColors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.danger,
      AppColors.success,
      AppColors.info,
      Colors.purple,
      Colors.teal,
    ];

    // Savings trend data
    final savingsLabels = monthLabels;
    final savingsData = monthlyIncome.asMap().entries.map((e) {
      final expense = monthlyExpenses[e.key];
      return e.value - expense;
    }).toList();

    // Summary stats
    final totalIncome = transactions.where((t) => !t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
    final totalExpenses = transactions.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
    final avgMonthlyExpense = monthlyExpenses.isNotEmpty
        ? (monthlyExpenses.reduce((a, b) => a + b) / monthlyExpenses.where((v) => v > 0).length).toDouble()
        : 0.0;
    final topCategory = sortedCategories.isNotEmpty ? sortedCategories.first.key : 'N/A';

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            expandedHeight: 100,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Reports & Analytics'),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [AppColors.darkSurface, AppColors.darkBackground]
                        : [AppColors.info.withOpacity(0.15), AppColors.lightBackground],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Trends'),
                Tab(text: 'Categories'),
              ],
              labelColor: AppColors.primary,
              unselectedLabelColor: isDark ? AppColors.gray400 : AppColors.gray500,
              indicatorColor: AppColors.primary,
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            // Overview Tab
            _buildOverviewTab(
              isDark, 
              currency, 
              totalIncome, 
              totalExpenses, 
              avgMonthlyExpense, 
              topCategory,
              goals,
            ),
            // Trends Tab
            _buildTrendsTab(
              isDark,
              currency,
              monthLabels,
              monthlyIncome,
              monthlyExpenses,
              savingsLabels,
              savingsData,
            ),
            // Categories Tab
            _buildCategoriesTab(
              isDark,
              currency,
              sortedCategories,
              chartColors,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(
    bool isDark,
    String currency,
    double totalIncome,
    double totalExpenses,
    double avgMonthlyExpense,
    String topCategory,
    List<dynamic> goals,
  ) {
    final netSavings = totalIncome - totalExpenses;
    final savingsRate = totalIncome > 0 ? (netSavings / totalIncome * 100) : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Financial Health Score
          GradientCard(
            colors: savingsRate > 20 
                ? [AppColors.success, const Color(0xFF6EE7B7)]
                : savingsRate > 0
                    ? [AppColors.accent, const Color(0xFFFCD34D)]
                    : [AppColors.danger, const Color(0xFFFCA5A5)],
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'Financial Health Score',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  savingsRate > 20 ? 'Excellent' : savingsRate > 0 ? 'Good' : 'Needs Attention',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Savings Rate: ${savingsRate.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Key Metrics
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildMetricCard('Total Income', '$currency${totalIncome.toStringAsFixed(0)}', 
                  AppColors.success, Icons.trending_up),
              _buildMetricCard('Total Expenses', '$currency${totalExpenses.toStringAsFixed(0)}', 
                  AppColors.danger, Icons.trending_down),
              _buildMetricCard('Net Savings', '$currency${netSavings.toStringAsFixed(0)}', 
                  AppColors.secondary, Icons.savings),
              _buildMetricCard('Avg Monthly', '$currency${avgMonthlyExpense.toStringAsFixed(0)}', 
                  AppColors.accent, Icons.calendar_month),
            ],
          ),
          const SizedBox(height: 16),
          // Additional Stats
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Additional Statistics',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildStatRow('Top Spending Category', topCategory, isDark),
                _buildStatRow('Active Goals', goals.length.toString(), isDark),
                _buildStatRow('Savings Rate', '${savingsRate.toStringAsFixed(1)}%', isDark),
                _buildStatRow('Budget Adherence', '${(100 - (totalExpenses / (totalIncome > 0 ? totalIncome : 1) * 100)).clamp(0, 100).toStringAsFixed(1)}%', isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsTab(
    bool isDark,
    String currency,
    List<String> labels,
    List<double> incomeData,
    List<double> expenseData,
    List<String> savingsLabels,
    List<double> savingsData,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Income vs Expenses',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        _buildLegend('Income', AppColors.success),
                        const SizedBox(width: 12),
                        _buildLegend('Expenses', AppColors.danger),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                IncomeExpenseBarChart(
                  labels: labels,
                  incomeData: incomeData,
                  expenseData: expenseData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Savings Trend',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                SavingsTrendLineChart(
                  data: savingsData,
                  labels: savingsLabels,
                  lineColor: AppColors.secondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab(
    bool isDark,
    String currency,
    List<MapEntry<String, double>> sortedCategories,
    List<Color> chartColors,
  ) {
    final totalSpending = sortedCategories.fold(0.0, (sum, e) => sum + e.value);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (sortedCategories.isNotEmpty)
            GlassCard(
              child: SpendingPieChart(
                data: Map.fromEntries(sortedCategories.take(8)),
                colors: chartColors,
              ),
            ),
          const SizedBox(height: 16),
          ...sortedCategories.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final percentage = totalSpending > 0 ? (item.value / totalSpending * 100) : 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: chartColors[index % chartColors.length],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.key,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    '$currency${item.value.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: chartColors[index % chartColors.length].withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: chartColors[index % chartColors.length],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.gray400 : AppColors.gray500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

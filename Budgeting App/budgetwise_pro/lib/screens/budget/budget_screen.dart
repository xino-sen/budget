import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../utils/theme.dart';
import '../../providers/providers.dart';
import '../../models/budget.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_progress.dart';
import '../../widgets/charts.dart';
import '../../widgets/empty_state.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgets = ref.watch(budgetProvider);
    final currency = ref.watch(currencyProvider);
    final now = DateTime.now();
    final currentMonth = DateFormat('MMMM').format(now);

    // Calculate totals
    final totalLimit = budgets.fold(0.0, (sum, b) => sum + b.limit);
    final totalSpent = budgets.fold(0.0, (sum, b) => sum + b.spent);
    final overallPercentage = totalLimit > 0 ? (totalSpent / totalLimit * 100) : 0;

    // Budget utilization data for chart
    final budgetItems = budgets.map((b) => BudgetItem(
      category: b.category,
      limit: b.limit,
      spent: b.spent,
      percentage: b.percentageUsed,
      color: Color(b.color),
    )).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            expandedHeight: 140,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Budget Planner'),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [AppColors.darkSurface, AppColors.darkBackground]
                        : [AppColors.accent.withOpacity(0.15), AppColors.lightBackground],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          // Overall Budget Summary
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GradientCard(
                colors: const [AppColors.accent, Color(0xFFFCD34D)],
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Overall Budget',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            currentMonth,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$currency${totalSpent.toStringAsFixed(0)} / $currency${totalLimit.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (overallPercentage / 100).clamp(0, 1),
                        minHeight: 12,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          overallPercentage > 100 
                              ? AppColors.danger 
                              : overallPercentage > 90 
                                  ? Colors.orange 
                                  : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${overallPercentage.toStringAsFixed(1)}% used',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          '$currency${(totalLimit - totalSpent).toStringAsFixed(0)} remaining',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Budget Categories
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.black,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddBudgetSheet(context, ref),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
            ),
          ),
          if (budgets.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                title: 'No budgets set',
                subtitle: 'Create your first budget category to start tracking',
                icon: Icons.pie_chart_outline,
              ),
            )
          else ...[
            // Budget Utilization Chart
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Budget Utilization',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      BudgetUtilizationChart(items: budgetItems),
                    ],
                  ),
                ),
              ),
            ),
            // Individual Budget Cards
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final budget = budgets[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: BudgetProgressCard(
                      category: budget.category,
                      icon: budget.icon ?? 'category',
                      limit: budget.limit,
                      spent: budget.spent,
                      color: Color(budget.color),
                      onTap: () => _showBudgetDetail(context, ref, budget),
                    ),
                  );
                },
                childCount: budgets.length,
              ),
            ),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
      floatingActionButton: budgets.isNotEmpty 
          ? FloatingActionButton.extended(
              onPressed: () => _showQuickSpendSheet(context, ref),
              icon: const Icon(Icons.remove_circle_outline),
              label: const Text('Spend'),
              backgroundColor: AppColors.danger,
            )
          : null,
    );
  }

  void _showAddBudgetSheet(BuildContext context, WidgetRef ref) {
    final categoryController = TextEditingController();
    final limitController = TextEditingController();
    String selectedIcon = 'category';
    Color selectedColor = AppColors.primary;

    final icons = [
      'restaurant', 'directions_car', 'receipt', 'shopping_bag',
      'movie', 'warning', 'savings', 'local_hospital',
      'school', 'subscriptions', 'home', 'flight',
    ];

    final colors = [
      AppColors.danger, AppColors.secondary, AppColors.accent, AppColors.success,
      AppColors.info, Colors.purple, Colors.teal, Colors.pink,
      Colors.indigo, Colors.orange, Colors.cyan, Colors.lime,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Create Budget',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    hintText: 'e.g., Food, Transportation',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: limitController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Budget Limit',
                    hintText: '10000',
                    prefixText: '₱ ',
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Color', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: colors.map((color) {
                    final isSelected = selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withOpacity(0.4),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (categoryController.text.isEmpty || limitController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill in all fields')),
                        );
                        return;
                      }
                      final now = DateTime.now();
                      final budget = Budget(
                        id: const Uuid().v4(),
                        category: categoryController.text,
                        limit: double.parse(limitController.text),
                        month: DateFormat('MMMM').format(now),
                        year: now.year,
                        icon: selectedIcon,
                        color: selectedColor.value,
                        createdAt: DateTime.now(),
                      );
                      ref.read(budgetProvider.notifier).addBudget(budget);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Budget created!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Create Budget', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showQuickSpendSheet(BuildContext context, WidgetRef ref) {
    final budgets = ref.read(budgetProvider);
    if (budgets.isEmpty) return;

    String selectedBudgetId = budgets.first.id;
    final amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Quick Spend',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: selectedBudgetId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                ),
                items: budgets.map((b) {
                  return DropdownMenuItem(
                    value: b.id,
                    child: Text('${b.category} (Remaining: ₱${(b.limit - b.spent).toStringAsFixed(0)})'),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => selectedBudgetId = value);
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₱ ',
                  prefixStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    final amount = double.tryParse(amountController.text);
                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Enter a valid amount')),
                      );
                      return;
                    }
                    final budget = budgets.firstWhere((b) => b.id == selectedBudgetId);
                    ref.read(budgetProvider.notifier).addSpending(selectedBudgetId, amount);
                    Navigator.pop(context);
                    
                    // Show warning if over budget
                    if (budget.spent + amount > budget.limit) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('You\'ve exceeded your ${budget.category} budget!'),
                          backgroundColor: AppColors.danger,
                        ),
                      );
                    } else if ((budget.spent + amount) / budget.limit > 0.9) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('You\'ve used 90% of your ${budget.category} budget'),
                          backgroundColor: AppColors.warning,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Spending recorded!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Record Spending', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBudgetDetail(BuildContext context, WidgetRef ref, Budget budget) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Color(budget.color).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    _getIconData(budget.icon ?? 'category'),
                    color: Color(budget.color),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.category,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${budget.month} ${budget.year}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? AppColors.gray400 
                              : AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailRow('Budget Limit', '₱${budget.limit.toStringAsFixed(0)}', AppColors.primary),
            _buildDetailRow('Amount Spent', '₱${budget.spent.toStringAsFixed(0)}', AppColors.danger),
            _buildDetailRow('Remaining', '₱${budget.remaining.toStringAsFixed(0)}', AppColors.success),
            _buildDetailRow('Percentage Used', '${budget.percentageUsed.toStringAsFixed(1)}%', 
              budget.isOverBudget ? AppColors.danger : AppColors.success),
            const SizedBox(height: 16),
            if (budget.isOverBudget)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You\'ve exceeded this budget by ₱${(budget.spent - budget.limit).toStringAsFixed(0)}',
                        style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(budgetProvider.notifier).deleteBudget(budget.id);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Delete Budget'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'restaurant': return Icons.restaurant;
      case 'directions_car': return Icons.directions_car;
      case 'receipt': return Icons.receipt;
      case 'shopping_bag': return Icons.shopping_bag;
      case 'movie': return Icons.movie;
      case 'warning': return Icons.warning;
      case 'savings': return Icons.savings;
      case 'local_hospital': return Icons.local_hospital;
      case 'school': return Icons.school;
      case 'subscriptions': return Icons.subscriptions;
      default: return Icons.category;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../utils/theme.dart';
import '../../providers/providers.dart';
import '../../models/goal.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_progress.dart';
import '../../widgets/empty_state.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goals = ref.watch(goalProvider);
    final currency = ref.watch(currencyProvider);

    final activeGoals = goals.where((g) => !g.isCompleted).toList();
    final completedGoals = goals.where((g) => g.isCompleted).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            expandedHeight: 140,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Savings Goals'),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [AppColors.darkSurface, AppColors.darkBackground]
                        : [AppColors.secondary.withOpacity(0.15), AppColors.lightBackground],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          // Summary
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      color: AppColors.secondary.withOpacity(0.1),
                      child: Column(
                        children: [
                          Text(
                            activeGoals.length.toString(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Active Goals',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.gray400 : AppColors.gray500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      color: AppColors.success.withOpacity(0.1),
                      child: Column(
                        children: [
                          Text(
                            completedGoals.length.toString(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.gray400 : AppColors.gray500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      color: AppColors.primary.withOpacity(0.1),
                      child: Column(
                        children: [
                          Text(
                            '$currency${ref.watch(goalProvider.notifier).totalSavings.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total Saved',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.gray400 : AppColors.gray500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Active Goals
          if (activeGoals.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Active Goals',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),
              ),
            ),
          if (activeGoals.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final goal = activeGoals[index];
                  return _buildGoalCard(context, ref, goal, currency);
                },
                childCount: activeGoals.length,
              ),
            ),
          // Completed Goals
          if (completedGoals.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Completed Goals',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),
              ),
            ),
          if (completedGoals.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final goal = completedGoals[index];
                  return _buildGoalCard(context, ref, goal, currency);
                },
                childCount: completedGoals.length,
              ),
            ),
          if (goals.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                title: 'No savings goals yet',
                subtitle: 'Create your first goal to start saving for your dreams',
                icon: Icons.flag_outlined,
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGoalSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New Goal'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, WidgetRef ref, Goal goal, String currency) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = goal.progressPercentage;
    final color = _getCategoryColor(goal.category);

    return GestureDetector(
      onTap: () => _showGoalDetail(context, ref, goal, currency),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    _getCategoryIcon(goal.category),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        goal.category,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.gray400 : AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (goal.isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: AppColors.success, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Done',
                          style: TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${progress.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        '${goal.remainingDays}d left',
                        style: TextStyle(
                          fontSize: 12,
                          color: goal.remainingDays < 30 ? AppColors.danger : AppColors.gray400,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AnimatedLinearProgress(
              progress: progress,
              height: 10,
              progressColor: goal.isCompleted ? AppColors.success : color,
              backgroundColor: isDark ? AppColors.gray700 : AppColors.gray200,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$currency${goal.currentSavings.toStringAsFixed(0)} saved',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.gray400 : AppColors.gray500,
                  ),
                ),
                Text(
                  '$currency${goal.targetAmount.toStringAsFixed(0)} target',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalDetail(BuildContext context, WidgetRef ref, Goal goal, String currency) {
    final savingsController = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_getCategoryColor(goal.category), _getCategoryColor(goal.category).withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    _getCategoryIcon(goal.category),
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Target: $currency${goal.targetAmount.toStringAsFixed(0)}',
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
            // Progress circle
            Center(
              child: AnimatedCircularProgress(
                progress: goal.progressPercentage,
                size: 150,
                strokeWidth: 15,
                progressColor: _getCategoryColor(goal.category),
                centerWidget: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${goal.progressPercentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Complete',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.gray400 
                            : AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat('Saved', '$currency${goal.currentSavings.toStringAsFixed(0)}', AppColors.success),
                _buildStat('Remaining', '$currency${goal.remainingAmount.toStringAsFixed(0)}', AppColors.danger),
                _buildStat('Daily Need', '$currency${goal.dailySavingsNeeded.toStringAsFixed(0)}', AppColors.secondary),
              ],
            ),
            const SizedBox(height: 16),
            // Recommendations
            if (!goal.isCompleted) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Recommendations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.white 
                      : AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              ..._getRecommendations(goal).map((rec) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: AppColors.accent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )),
            ],
            const SizedBox(height: 24),
            // Add savings
            if (!goal.isCompleted) ...[
              TextField(
                controller: savingsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Add Savings Amount',
                  prefixText: '₱ ',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final amount = double.tryParse(savingsController.text);
                    if (amount != null && amount > 0) {
                      ref.read(goalProvider.notifier).addSavings(goal.id, amount);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Added $currency${amount.toStringAsFixed(0)} to ${goal.name}!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.savings),
                  label: const Text('Add to Savings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(goalProvider.notifier).deleteGoal(goal.id);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Delete Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  List<String> _getRecommendations(Goal goal) {
    final cat = goalCategories.firstWhere(
      (c) => c.name.toLowerCase() == goal.category.toLowerCase(),
      orElse: () => goalCategories.last,
    );
    return [
      cat.recommendation,
      'Save ₱${goal.monthlySavingsPlan.toStringAsFixed(0)} per month to reach your goal',
      'You need ₱${goal.dailySavingsNeeded.toStringAsFixed(0)} per day to stay on track',
    ];
  }

  void _showAddGoalSheet(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final monthlyController = TextEditingController();
    String selectedCategory = 'Phone';
    String selectedPriority = 'Medium';
    DateTime deadline = DateTime.now().add(const Duration(days: 365));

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
                  'Create Savings Goal',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Goal Name',
                    hintText: 'e.g., New iPhone 15',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target Amount',
                    hintText: '75000',
                    prefixText: '₱ ',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: monthlyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monthly Savings Plan',
                    hintText: '5000',
                    prefixText: '₱ ',
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: goalCategories.map((cat) {
                    final isSelected = selectedCategory == cat.name;
                    return ChoiceChip(
                      label: Text(cat.name),
                      selected: isSelected,
                      selectedColor: AppColors.secondary,
                      onSelected: (_) => setState(() => selectedCategory = cat.name),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('Priority', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['Low', 'Medium', 'High'].map((p) {
                    final isSelected = selectedPriority == p;
                    return ChoiceChip(
                      label: Text(p),
                      selected: isSelected,
                      selectedColor: p == 'High' 
                          ? AppColors.danger 
                          : p == 'Medium' 
                              ? AppColors.warning 
                              : AppColors.success,
                      onSelected: (_) => setState(() => selectedPriority = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today, color: AppColors.secondary),
                  title: const Text('Deadline'),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(deadline)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: deadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                    );
                    if (date != null) setState(() => deadline = date);
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (nameController.text.isEmpty || amountController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill in all fields')),
                        );
                        return;
                      }
                      final goal = Goal(
                        id: const Uuid().v4(),
                        name: nameController.text,
                        targetAmount: double.parse(amountController.text),
                        monthlySavingsPlan: double.tryParse(monthlyController.text) ?? 0,
                        deadline: deadline,
                        priority: selectedPriority,
                        category: selectedCategory,
                        createdAt: DateTime.now(),
                      );
                      ref.read(goalProvider.notifier).addGoal(goal);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Goal created successfully!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    icon: const Icon(Icons.flag),
                    label: const Text('Create Goal', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'phone': return const Color(0xFF3B82F6);
      case 'laptop': return const Color(0xFF8B5CF6);
      case 'computer': return const Color(0xFFEC4899);
      case 'tablet': return const Color(0xFF14B8A6);
      case 'camera': return const Color(0xFFF59E0B);
      case 'motorcycle': return const Color(0xFFEF4444);
      case 'vacation': return const Color(0xFF06B6D4);
      case 'house': return const Color(0xFF10B981);
      case 'car': return const Color(0xFF6366F1);
      default: return AppColors.secondary;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'phone': return Icons.smartphone;
      case 'laptop': return Icons.laptop_mac;
      case 'computer': return Icons.computer;
      case 'tablet': return Icons.tablet_mac;
      case 'camera': return Icons.camera_alt;
      case 'motorcycle': return Icons.two_wheeler;
      case 'vacation': return Icons.beach_access;
      case 'house': return Icons.home;
      case 'car': return Icons.directions_car;
      default: return Icons.savings;
    }
  }
}

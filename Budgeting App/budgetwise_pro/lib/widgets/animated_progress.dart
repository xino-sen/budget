import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/theme.dart';

class AnimatedCircularProgress extends StatefulWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color progressColor;
  final Color backgroundColor;
  final Widget? centerWidget;
  final Duration duration;

  const AnimatedCircularProgress({
    Key? key,
    required this.progress,
    this.size = 120,
    this.strokeWidth = 12,
    this.progressColor = AppColors.primary,
    this.backgroundColor = AppColors.gray200,
    this.centerWidget,
    this.duration = const Duration(milliseconds: 1500),
  }) : super(key: key);

  @override
  State<AnimatedCircularProgress> createState() => _AnimatedCircularProgressState();
}

class _AnimatedCircularProgressState extends State<AnimatedCircularProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: 0,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _CircularProgressPainter(
              progress: _animation.value,
              strokeWidth: widget.strokeWidth,
              progressColor: widget.progressColor,
              backgroundColor: widget.backgroundColor,
            ),
            child: Center(child: widget.centerWidget),
          ),
        );
      },
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color progressColor;
  final Color backgroundColor;

  _CircularProgressPainter({
    required this.progress,
    required this.strokeWidth,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          progressColor,
          progressColor.withOpacity(0.7),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * (progress / 100);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AnimatedLinearProgress extends StatefulWidget {
  final double progress;
  final double height;
  final Color progressColor;
  final Color backgroundColor;
  final Duration duration;
  final BorderRadius? borderRadius;

  const AnimatedLinearProgress({
    Key? key,
    required this.progress,
    this.height = 12,
    this.progressColor = AppColors.primary,
    this.backgroundColor = AppColors.gray200,
    this.duration = const Duration(milliseconds: 1000),
    this.borderRadius,
  }) : super(key: key);

  @override
  State<AnimatedLinearProgress> createState() => _AnimatedLinearProgressState();
}

class _AnimatedLinearProgressState extends State<AnimatedLinearProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedLinearProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: 0,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: isDark ? AppColors.gray700 : widget.backgroundColor,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.height / 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _animation.value / 100,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.progressColor,
                    widget.progressColor.withOpacity(0.8),
                  ],
                ),
                borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.height / 2),
                boxShadow: [
                  BoxShadow(
                    color: widget.progressColor.withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class BudgetProgressCard extends StatelessWidget {
  final String category;
  final String icon;
  final double limit;
  final double spent;
  final Color color;
  final VoidCallback? onTap;

  const BudgetProgressCard({
    Key? key,
    required this.category,
    required this.icon,
    required this.limit,
    required this.spent,
    required this.color,
    this.onTap,
  }) : super(key: key);

  double get percentage => limit > 0 ? (spent / limit * 100).clamp(0, 100) : 0;
  bool get isOverBudget => spent > limit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          boxShadow: [AppShadows.lightSmall],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getIconData(icon),
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatCurrency(spent)} / ${_formatCurrency(limit)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.gray400 : AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isOverBudget 
                        ? AppColors.danger.withOpacity(0.15) 
                        : percentage >= 90 
                            ? AppColors.warning.withOpacity(0.15) 
                            : color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isOverBudget 
                          ? AppColors.danger 
                          : percentage >= 90 
                              ? AppColors.warning 
                              : color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedLinearProgress(
              progress: percentage,
              height: 10,
              progressColor: isOverBudget 
                  ? AppColors.danger 
                  : percentage >= 90 
                      ? AppColors.warning 
                      : color,
              backgroundColor: isDark ? AppColors.gray700 : AppColors.gray200,
            ),
            if (isOverBudget) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, 
                    color: AppColors.danger, 
                    size: 14
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Over budget by ${_formatCurrency(spent - limit)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.danger,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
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

  String _formatCurrency(double amount) {
    return '₱${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }
}

class GoalProgressCard extends StatelessWidget {
  final String name;
  final double targetAmount;
  final double currentSavings;
  final DateTime deadline;
  final String category;
  final Color color;
  final VoidCallback? onTap;

  const GoalProgressCard({
    Key? key,
    required this.name,
    required this.targetAmount,
    required this.currentSavings,
    required this.deadline,
    required this.category,
    required this.color,
    this.onTap,
  }) : super(key: key);

  double get progress => (currentSavings / targetAmount * 100).clamp(0, 100);
  double get remaining => targetAmount - currentSavings;
  int get remainingDays => deadline.difference(DateTime.now()).inDays;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          boxShadow: [AppShadows.lightSmall],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.gray400 : AppColors.gray500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: remainingDays < 30 ? AppColors.danger : AppColors.gray400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$remainingDays days left',
                            style: TextStyle(
                              fontSize: 12,
                              color: remainingDays < 30 ? AppColors.danger : (isDark ? AppColors.gray400 : AppColors.gray500),
                              fontWeight: remainingDays < 30 ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                      'Complete',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            AnimatedLinearProgress(
              progress: progress,
              height: 12,
              progressColor: color,
              backgroundColor: isDark ? AppColors.gray700 : AppColors.gray200,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildAmountColumn('Saved', currentSavings, color),
                _buildAmountColumn('Remaining', remaining, AppColors.danger),
                _buildAmountColumn('Target', targetAmount, AppColors.secondary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountColumn(String label, double amount, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '₱${_formatAmount(amount)}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k';
    }
    return amount.toStringAsFixed(0);
  }

  IconData _getCategoryIcon() {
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

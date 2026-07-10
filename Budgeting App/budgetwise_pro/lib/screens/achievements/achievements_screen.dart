import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/theme.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/empty_state.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final achievements = ref.watch(achievementProvider);
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;
    final totalCount = achievements.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GradientCard(
                colors: const [Colors.orange, Colors.deepOrange],
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 48,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$unlockedCount / $totalCount',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Achievements Unlocked',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: totalCount > 0 ? unlockedCount / totalCount : 0,
                        minHeight: 10,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Your Badges',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.white : AppColors.black,
                ),
              ),
            ),
          ),
          if (achievements.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                title: 'No achievements yet',
                subtitle: 'Start using the app to unlock achievements!',
                icon: Icons.emoji_events_outlined,
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final achievement = achievements[index];
                  return _buildAchievementCard(context, achievement);
                },
                childCount: achievements.length,
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 30)),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(BuildContext context, dynamic achievement) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUnlocked = achievement.isUnlocked;
    
    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.6,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: isUnlocked
                    ? LinearGradient(
                        colors: [Color(achievement.color), Color(achievement.color).withOpacity(0.7)],
                      )
                    : null,
                color: isUnlocked ? null : (isDark ? AppColors.gray700 : AppColors.gray200),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                _getIconData(achievement.icon),
                color: isUnlocked ? Colors.white : (isDark ? AppColors.gray500 : AppColors.gray400),
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        achievement.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isUnlocked
                              ? (isDark ? AppColors.white : AppColors.black)
                              : (isDark ? AppColors.gray500 : AppColors.gray400),
                        ),
                      ),
                      if (isUnlocked) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.check_circle, color: AppColors.success, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    achievement.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.gray400 : AppColors.gray500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: achievement.progressPercentage / 100,
                      minHeight: 6,
                      backgroundColor: isDark ? AppColors.gray700 : AppColors.gray200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isUnlocked ? Color(achievement.color) : AppColors.gray400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${achievement.progress} / ${achievement.target}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.gray500 : AppColors.gray400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'flag': return Icons.flag;
      case 'savings': return Icons.savings;
      case 'local_fire_department': return Icons.local_fire_department;
      case 'receipt_long': return Icons.receipt_long;
      case 'military_tech': return Icons.military_tech;
      case 'emoji_events': return Icons.emoji_events;
      case 'self_improvement': return Icons.self_improvement;
      case 'account_balance': return Icons.account_balance;
      default: return Icons.star;
    }
  }
}

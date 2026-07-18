import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import 'roadmap_provider.dart';

class RoadmapListScreen extends ConsumerWidget {
  const RoadmapListScreen({super.key});

  IconData _getIconData(String name) {
    switch (name) {
      case 'phone_android':
        return Icons.phone_android;
      case 'web':
        return Icons.web;
      case 'code':
        return Icons.code;
      case 'terminal':
        return Icons.terminal;
      case 'layers':
        return Icons.layers;
      default:
        return Icons.map;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmaps = ref.watch(roadmapProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Roadmaps'),
      ),
      body: SafeArea(
        child: roadmaps.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  _buildProgressDashboard(theme, isDark, roadmaps),
                  const SizedBox(height: 32),
                  Text(
                    'Explore Learning Tracks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...roadmaps.map((roadmap) => _buildRoadmapCard(context, theme, isDark, roadmap)),
                ],
              ),
      ),
    );
  }

  Widget _buildProgressDashboard(ThemeData theme, bool isDark, List<Roadmap> roadmaps) {
    int totalMilestones = 0;
    int completedMilestones = 0;
    for (final rm in roadmaps) {
      totalMilestones += rm.milestones.length;
      completedMilestones += rm.milestones.where((m) => m.isCompleted).length;
    }
    final double overallProgress = totalMilestones == 0 ? 0.0 : completedMilestones / totalMilestones;
    final int overallPercent = (overallProgress * 100).round();

    final bool hasApprentice = completedMilestones >= 1;
    final bool hasPractitioner = completedMilestones >= 4;
    final bool hasSpecialist = completedMilestones >= 10;
    final bool hasExpert = completedMilestones >= 20;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OVERALL PATHWAY PROGRESS',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completedMilestones / $totalMilestones Milestones',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$overallPercent% Complete',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: overallProgress,
                minHeight: 8,
                color: AppColors.success,
                backgroundColor: isDark ? Colors.grey[850] : Colors.grey[200],
              ),
            ),
            const Divider(height: 36),
            Text(
              'Roadmap Achievement Badges',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBadgeIcon('Apprentice', Icons.shield_outlined, Colors.brown, hasApprentice, theme),
                _buildBadgeIcon('Practitioner', Icons.stars_outlined, Colors.blueGrey, hasPractitioner, theme),
                _buildBadgeIcon('Specialist', Icons.workspace_premium_outlined, Colors.amber, hasSpecialist, theme),
                _buildBadgeIcon('Expert', Icons.military_tech_outlined, Colors.purple, hasExpert, theme),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeIcon(String name, IconData icon, Color badgeColor, bool isUnlocked, ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUnlocked ? badgeColor.withOpacity(0.15) : Colors.grey.withOpacity(0.08),
            shape: BoxShape.circle,
            border: Border.all(
              color: isUnlocked ? badgeColor.withOpacity(0.4) : Colors.grey.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            color: isUnlocked ? badgeColor : Colors.grey[400],
            size: 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: TextStyle(
            fontSize: 9,
            fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
            color: isUnlocked ? null : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildRoadmapCard(BuildContext context, ThemeData theme, bool isDark, Roadmap roadmap) {
    final compPercentage = (roadmap.progress * 100).round();
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Card(
        elevation: 0,
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: InkWell(
          onTap: () {
            context.go('/roadmaps/${roadmap.id}');
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _getIconData(roadmap.icon),
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            roadmap.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${roadmap.milestones.length} milestones checkpoints',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  roadmap.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Learning Progress',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$compPercentage%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: roadmap.progress,
                    minHeight: 6,
                    color: AppColors.success,
                    backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

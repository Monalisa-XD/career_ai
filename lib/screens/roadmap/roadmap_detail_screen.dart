import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import 'roadmap_provider.dart';
import '../bookmark/bookmark_provider.dart';

class RoadmapDetailScreen extends ConsumerStatefulWidget {
  final String roadmapId;

  const RoadmapDetailScreen({
    super.key,
    required this.roadmapId,
  });

  @override
  ConsumerState<RoadmapDetailScreen> createState() => _RoadmapDetailScreenState();
}

class _RoadmapDetailScreenState extends ConsumerState<RoadmapDetailScreen> {
  // Keeps track of which milestone index is currently expanded
  int _expandedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final roadmaps = ref.watch(roadmapProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Fetch roadmap by ID safely
    final roadmap = roadmaps.isNotEmpty
        ? roadmaps.firstWhere((r) => r.id == widget.roadmapId,
            orElse: () => Roadmap(id: '', title: 'Not Found', description: '', icon: '', milestones: []))
        : null;

    if (roadmap == null || roadmap.id.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Roadmap not found!')),
      );
    }

    final totalMilestones = roadmap.milestones.length;
    final progressPercentage = (roadmap.progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(roadmap.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/roadmaps'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header description block
              Text(
                roadmap.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Progress gauge box
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Path Completion Rate',
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$progressPercentage%',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: roadmap.progress,
                        minHeight: 8,
                        color: AppColors.success,
                        backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              Text(
                'Milestone Timeline',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Timeline builder
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalMilestones,
                itemBuilder: (context, index) {
                  final milestone = roadmap.milestones[index];
                  final isExpanded = _expandedIndex == index;
                  final isLast = index == totalMilestones - 1;

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left Node Timeline Graphics
                        _buildTimelineNode(isDark, milestone.isCompleted, isLast),
                        
                        // Right Node Content Card
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16.0, bottom: 24.0),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _expandedIndex = isExpanded ? -1 : index;
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isExpanded
                                        ? AppColors.primary.withOpacity(0.3)
                                        : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                    width: isExpanded ? 2 : 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          // Completion Checkbox
                                          Transform.scale(
                                            scale: 0.9,
                                            child: Checkbox(
                                              value: milestone.isCompleted,
                                              activeColor: AppColors.success,
                                              onChanged: (val) {
                                                ref
                                                    .read(roadmapProvider.notifier)
                                                    .toggleMilestone(roadmap.id, milestone.id);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              milestone.title,
                                              style: theme.textTheme.titleSmall?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                decoration: milestone.isCompleted
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                                color: milestone.isCompleted
                                                    ? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            isExpanded ? Icons.expand_less : Icons.expand_more,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                      if (isExpanded) ...[
                                        const Divider(height: 20),
                                        Text(
                                          milestone.description,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        // Skill Chips list
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: milestone.skills.map((skill) {
                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: isDark ? Colors.grey[900] : Colors.grey[200],
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                skill,
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                        const SizedBox(height: 16),
                                        // Study Tip Callout Box
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.primary),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'STUDY TIP',
                                                    style: theme.textTheme.bodySmall?.copyWith(
                                                      color: AppColors.primary,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 10,
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                milestone.studyTip,
                                                style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        // Bookmark Action
                                        TextButton.icon(
                                          onPressed: () {
                                            final isSaved = ref.read(bookmarkProvider).any((item) => item.content == milestone.studyTip && item.type == 'career_tip');
                                            if (isSaved) {
                                              ref.read(bookmarkProvider.notifier).removeBookmarkByContent(milestone.studyTip, 'career_tip');
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Study Tip removed from bookmarks.'),
                                                  duration: Duration(seconds: 1),
                                                ),
                                              );
                                            } else {
                                              ref.read(bookmarkProvider.notifier).addBookmark(
                                                type: 'career_tip',
                                                title: '${roadmap.title}: ${milestone.title}',
                                                content: milestone.studyTip,
                                                supplementary: 'Milestone Focus: ${milestone.description}',
                                              );
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Study Tip saved to bookmarks!'),
                                                  backgroundColor: AppColors.success,
                                                  duration: Duration(seconds: 1),
                                                ),
                                              );
                                            }
                                          },
                                          icon: Icon(
                                            ref.watch(bookmarkProvider).any((item) => item.content == milestone.studyTip && item.type == 'career_tip')
                                                ? Icons.bookmark
                                                : Icons.bookmark_add_outlined,
                                            size: 16,
                                          ),
                                          label: Text(
                                            ref.watch(bookmarkProvider).any((item) => item.content == milestone.studyTip && item.type == 'career_tip')
                                                ? 'Saved'
                                                : 'Save Study Tip',
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineNode(bool isDark, bool isCompleted, bool isLast) {
    final activeColor = isCompleted ? AppColors.success : AppColors.primary;

    return Column(
      children: [
        // Top line
        Container(
          width: 2,
          height: 12,
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        // Circle indicator
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? activeColor : Colors.transparent,
            border: Border.all(
              color: activeColor,
              width: 3,
            ),
          ),
          child: isCompleted
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        ),
        // Connector line extending downwards
        Expanded(
          child: Container(
            width: isLast ? 0 : 2,
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ],
    );
  }
}

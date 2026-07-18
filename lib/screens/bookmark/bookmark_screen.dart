import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import 'bookmark_provider.dart';

class BookmarkScreen extends ConsumerWidget {
  const BookmarkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarkProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saved Resources'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
          ),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            tabs: const [
              Tab(text: 'Questions', icon: Icon(Icons.forum_outlined, size: 20)),
              Tab(text: 'Roadmaps', icon: Icon(Icons.map_outlined, size: 20)),
              Tab(text: 'Resume Tips', icon: Icon(Icons.description_outlined, size: 20)),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _buildCategoryList(context, ref, theme, isDark, bookmarks, 'question'),
              _buildCategoryList(context, ref, theme, isDark, bookmarks, 'career_tip'),
              _buildCategoryList(context, ref, theme, isDark, bookmarks, 'resume_suggestion'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    bool isDark,
    List<BookmarkItem> items,
    String type,
  ) {
    final filtered = items.where((item) => item.type == type).toList();

    if (filtered.isEmpty) {
      return _buildEmptyState(theme, isDark, type);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24.0),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        final formattedDate = DateFormat('MMM dd, yyyy').format(item.savedAt);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getCategoryColor(type).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getCategoryIcon(type),
                  color: _getCategoryColor(type),
                  size: 20,
                ),
              ),
              title: Text(
                item.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'Saved on $formattedDate',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () {
                  ref.read(bookmarkProvider.notifier).removeBookmark(item.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Item removed from bookmarks.'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Saved core content
                      Text(
                        item.content,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                      if (item.supplementary != null && item.supplementary!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        // Saved detailed ideal guidelines
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[900] : Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getSupplementaryHeader(type).toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _getCategoryColor(type),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.supplementary!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme, bool isDark, String type) {
    String message = '';
    IconData icon = Icons.bookmark_border;
    Color color = AppColors.primary;

    switch (type) {
      case 'question':
        message = 'No saved interview questions yet. Complete AI Mock Interviews and tap the save button to bookmark helpful questions!';
        icon = Icons.forum_outlined;
        color = AppColors.primary;
        break;
      case 'career_tip':
        message = 'No saved roadmaps tips yet. Explore Career Roadmaps and bookmark study tips to see them here!';
        icon = Icons.map_outlined;
        color = AppColors.secondary;
        break;
      case 'resume_suggestion':
        message = 'No saved resume tips yet. Scan your PDF resume and save grammar or keyword suggestions to improve later!';
        icon = Icons.description_outlined;
        color = AppColors.accent;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: color),
            ),
            const SizedBox(height: 24),
            Text(
              'Bookmarks Empty',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String type) {
    switch (type) {
      case 'question':
        return AppColors.primary;
      case 'career_tip':
        return AppColors.secondary;
      case 'resume_suggestion':
        return AppColors.accent;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String type) {
    switch (type) {
      case 'question':
        return Icons.forum_outlined;
      case 'career_tip':
        return Icons.map_outlined;
      case 'resume_suggestion':
        return Icons.edit_note;
      default:
        return Icons.bookmark;
    }
  }

  String _getSupplementaryHeader(String type) {
    switch (type) {
      case 'question':
        return 'Ideal Interview Response';
      case 'career_tip':
        return 'Roadmap Study Tip';
      case 'resume_suggestion':
        return 'AI Optimization Advice';
      default:
        return 'Additional Information';
    }
  }
}

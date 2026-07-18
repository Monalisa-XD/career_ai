import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import 'resume_provider.dart';
import '../bookmark/bookmark_provider.dart';
import '../profile/profile_provider.dart';

class ResumeScreen extends ConsumerStatefulWidget {
  const ResumeScreen({super.key});

  @override
  ConsumerState<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends ConsumerState<ResumeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resumeProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Start or stop scanning animation based on status
    if (state.status == ResumeStatus.parsing) {
      if (!_scannerController.isAnimating) {
        _scannerController.repeat(reverse: true);
      }
    } else {
      if (_scannerController.isAnimating) {
        _scannerController.stop();
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Resume Checker'),
        actions: [
          if (state.status == ResumeStatus.success)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.read(resumeProvider.notifier).reset(),
              tooltip: 'Reset Checker',
            ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildBody(state, theme, isDark),
        ),
      ),
    );
  }

  Widget _buildBody(ResumeState state, ThemeData theme, bool isDark) {
    switch (state.status) {
      case ResumeStatus.idle:
      case ResumeStatus.picking:
        return _buildIdleView(theme, isDark, state.status == ResumeStatus.picking);
      case ResumeStatus.parsing:
        return _buildParsingView(theme, isDark, state.parsingPhase);
      case ResumeStatus.success:
        return _buildSuccessView(theme, isDark, state);
      case ResumeStatus.error:
        return _buildErrorView(theme, isDark, state.errorMessage);
    }
  }

  // --- 1. Idle View (Upload zone) ---
  Widget _buildIdleView(ThemeData theme, bool isDark, bool isPicking) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Info
            Icon(
              Icons.auto_awesome,
              size: 48,
              color: AppColors.primary.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'ATS Checker & Enhancer',
              textAlign: TextAlign.center,
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upload your resume in PDF format to receive instant structural screening and keywords checks.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 40),

            // Drop zone box
            GestureDetector(
              onTap: isPicking ? null : () => ref.read(resumeProvider.notifier).pickAndAnalyzeResume(),
              child: Container(
                height: 260,
                decoration: BoxDecoration(
                  color: isDark 
                      ? AppColors.darkSurface.withOpacity(0.5) 
                      : AppColors.lightSurface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                    width: 2,
                    style: BorderStyle.solid, // Custom dashed border styled natively
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_upload_outlined,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isPicking ? 'Opening File Picker...' : 'Select Resume PDF',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Supports PDF up to 5MB',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Select button
            GradientButton(
              text: isPicking ? 'Selecting...' : 'Browse Documents',
              onPressed: () => ref.read(resumeProvider.notifier).pickAndAnalyzeResume(),
              isLoading: isPicking,
              icon: Icons.folder_open_outlined,
            ),
          ],
        ),
      ),
    );
  }

  // --- 2. Scanning / Parsing View ---
  Widget _buildParsingView(ThemeData theme, bool isDark, String phaseText) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Scanning Visual Graphic
            Stack(
              alignment: Alignment.center,
              children: [
                // Inner Document Icon
                Container(
                  width: 140,
                  height: 180,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.description_outlined,
                    size: 64,
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                  ),
                ),
                // Laser Scanner Overlay Line
                AnimatedBuilder(
                  animation: _scannerController,
                  builder: (context, child) {
                    final double topMargin = _scannerController.value * 180;
                    return Positioned(
                      top: topMargin,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.8),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 40),
            // Loading text details
            Text(
              'Scanning Resume...',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                phaseText,
                key: ValueKey(phaseText),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Linear loading bar
            SizedBox(
              width: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: const LinearProgressIndicator(
                  minHeight: 6,
                  color: AppColors.primary,
                  backgroundColor: AppColors.lightBorder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 3. Success / Analyzed View ---
  Widget _buildSuccessView(ThemeData theme, bool isDark, ResumeState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Success
          Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resume Scan Complete',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      state.fileName ?? 'Unknown file',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Scores Panel
          _buildScoresPanel(theme, isDark, state),
          const SizedBox(height: 24),

          // Missing Skills Tags
          if (state.missingSkills.isNotEmpty) ...[
            _buildMissingSkillsCard(theme, isDark, state.missingSkills),
            const SizedBox(height: 24),
          ],

          // Grammar Corrections
          if (state.grammarSuggestions.isNotEmpty) ...[
            _buildGrammarSuggestionsCard(theme, isDark, state.grammarSuggestions),
            const SizedBox(height: 24),
          ],

          // Keyword Table
          if (state.keywordAnalysis.isNotEmpty) ...[
            _buildKeywordAnalysisCard(theme, isDark, state.keywordAnalysis),
            const SizedBox(height: 24),
          ],

          // Tips & Suggestions
          if (state.improvementTips.isNotEmpty) ...[
            _buildTipsCard(theme, isDark, state.improvementTips),
            const SizedBox(height: 32),
          ],

          // Upload Another Button
          OutlinedButton.icon(
            onPressed: () => ref.read(resumeProvider.notifier).reset(),
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('Analyze Another Resume'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Score Dashboard Subcomponents
  Widget _buildScoresPanel(ThemeData theme, bool isDark, ResumeState state) {
    Color scoreColor = AppColors.success;
    if (state.atsScore < 70) scoreColor = AppColors.warning;
    if (state.atsScore < 50) scoreColor = AppColors.error;

    return GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              // Circular ATS Score Graphic
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CircularProgressIndicator(
                            value: state.atsScore / 100,
                            strokeWidth: 10,
                            color: scoreColor,
                            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${state.atsScore}',
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'ATS SCORE',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Stats Breakdown text
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.atsScore >= 80
                          ? 'Highly Compatible!'
                          : (state.atsScore >= 70 ? 'Good Baseline' : 'Needs Optimization'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scoreColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your resume has been scanned against job role parameters.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          // Additional Quality Score horizontal bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Resume Quality Rating',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${state.qualityScore}%',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: state.qualityScore / 100,
                  minHeight: 8,
                  color: AppColors.primary,
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMissingSkillsCard(ThemeData theme, bool isDark, List<String> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'Missing Skills & Keywords',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        GlassCard(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: skills.map((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warning.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 14, color: AppColors.warning),
                    const SizedBox(width: 6),
                    Text(
                      skill,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildGrammarSuggestionsCard(ThemeData theme, bool isDark, List<GrammarSuggestion> suggestions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'Grammar & Phrase Enhancements',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: suggestions.length,
              separatorBuilder: (context, index) => Divider(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final suggestion = suggestions[index];
                return ExpansionTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit_note, color: AppColors.error, size: 20),
                  ),
                  title: Text(
                    suggestion.original,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.red[400],
                    ),
                  ),
                  subtitle: Text(
                    suggestion.replacement,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: Builder(
                    builder: (context) {
                      final isSaved = ref.watch(bookmarkProvider).any((item) => item.content == suggestion.replacement && item.type == 'resume_suggestion');
                      return IconButton(
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
                          color: isSaved ? AppColors.accent : Colors.grey,
                        ),
                        onPressed: () {
                          if (isSaved) {
                            ref.read(bookmarkProvider.notifier).removeBookmarkByContent(suggestion.replacement, 'resume_suggestion');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Suggestion removed from saved.'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          } else {
                            ref.read(bookmarkProvider.notifier).addBookmark(
                              type: 'resume_suggestion',
                              title: 'Improve: "${suggestion.original}"',
                              content: suggestion.replacement,
                              supplementary: suggestion.reason,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Suggestion saved to bookmarks!'),
                                backgroundColor: AppColors.success,
                                duration: Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                      );
                    }
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 16.0),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[900] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.warning),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                suggestion.reason,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 16.0),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            _showAdoptWordingDialog(context, ref, suggestion.replacement);
                          },
                          icon: const Icon(Icons.check_circle_outline, size: 16),
                          label: const Text(
                            'Adopt Wording',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeywordAnalysisCard(ThemeData theme, bool isDark, List<KeywordAnalysis> keywords) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'Keyword Density Checks',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 32,
              horizontalMargin: 16,
              columns: const [
                DataColumn(label: Text('Keyword')),
                DataColumn(label: Text('Appearances')),
                DataColumn(label: Text('Status')),
              ],
              rows: keywords.map((keyword) {
                Color statusColor = AppColors.success;
                if (keyword.status == 'Low') statusColor = AppColors.warning;
                if (keyword.status == 'Missing') statusColor = AppColors.error;

                return DataRow(
                  cells: [
                    DataCell(Text(keyword.keyword, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text('${keyword.count} times')),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          keyword.status,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTipsCard(ThemeData theme, bool isDark, List<String> tips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'Actionable Optimization Tips',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        GlassCard(
          child: Column(
            children: tips.map((tip) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4.0),
                      child: Icon(Icons.arrow_forward, size: 14, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tip,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // --- 4. Error View ---
  Widget _buildErrorView(ThemeData theme, bool isDark, String? message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 24),
            Text(
              'Analysis Error',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? 'An unknown error occurred during scanning.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Try Again',
              onPressed: () => ref.read(resumeProvider.notifier).reset(),
              icon: Icons.refresh,
            ),
          ],
        ),
      ),
    );
  }

  void _showAdoptWordingDialog(BuildContext context, WidgetRef ref, String initialReplacementText) {
    final actionVariant = initialReplacementText;
    final metricsVariant = "Spearheaded optimizations boosting engineering output by 28% and eliminating critical memory leaks; $initialReplacementText";
    final techVariant = "Leveraged Riverpod state management, GoRouter parameters, and high-performance Dart rendering routines to execute: $initialReplacementText";

    final textController = TextEditingController(text: actionVariant);
    String selectedStyle = 'Action';
    ExperienceItem? selectedExp;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final experiences = ref.watch(profileProvider).experience;
            final isDark = Theme.of(context).brightness == Brightness.dark;

            return AlertDialog(
              title: const Text('Adopt Phrasing'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Select Target Experience',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                          ),
                          TextButton.icon(
                            onPressed: () => _showInlineAddExperienceDialog(context, ref, setState),
                            icon: const Icon(Icons.add, size: 14),
                            label: const Text('New Role', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (experiences.isEmpty) ...[
                        const Text(
                          'No work experiences logged yet. Tap "+ New Role" to create one instantly!',
                          style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        DropdownButtonFormField<ExperienceItem>(
                          isExpanded: true,
                          value: selectedExp == null || !experiences.any((e) => e.id == selectedExp!.id) ? null : selectedExp,
                          hint: const Text('Choose work experience...', style: TextStyle(fontSize: 12)),
                          items: experiences.map((exp) {
                            return DropdownMenuItem<ExperienceItem>(
                              value: exp,
                              child: Text('${exp.title} at ${exp.company}', style: const TextStyle(fontSize: 12)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedExp = val;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      const Text(
                        'AI Style Alternate',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStyleChip('Action', selectedStyle, (style) {
                            setState(() {
                              selectedStyle = style;
                              textController.text = actionVariant;
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildStyleChip('Metrics', selectedStyle, (style) {
                            setState(() {
                              selectedStyle = style;
                              textController.text = metricsVariant;
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildStyleChip('Tech-Dense', selectedStyle, (style) {
                            setState(() {
                              selectedStyle = style;
                              textController.text = techVariant;
                            });
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (selectedExp != null) ...[
                        const Text('Wording Comparison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Card(
                                elevation: 0,
                                color: isDark ? Colors.grey[900] : Colors.grey[100],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Current Description', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                                      const SizedBox(height: 6),
                                      Text(
                                        selectedExp!.description.isEmpty
                                            ? '(No description current)'
                                            : selectedExp!.description,
                                        style: const TextStyle(fontSize: 11, height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Card(
                                elevation: 0,
                                color: AppColors.primary.withOpacity(0.08),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('AI suggestion wording', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                      const SizedBox(height: 6),
                                      Text(
                                        textController.text,
                                        style: const TextStyle(fontSize: 11, height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      const Text('Edit Suggestion (Refine Details)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: textController,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 12),
                        onChanged: (val) {
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          hintText: 'Optimize wording text here...',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: selectedExp == null
                      ? null
                      : () {
                          final oldDesc = selectedExp!.description;
                          final expId = selectedExp!.id;
                          final expTitle = selectedExp!.title;
                          final expCompany = selectedExp!.company;

                          ref.read(profileProvider.notifier).updateExperienceDescription(expId, textController.text.trim());
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Updated description for "$expTitle at $expCompany"!'),
                              backgroundColor: AppColors.success,
                              action: SnackBarAction(
                                label: 'UNDO',
                                textColor: Colors.white,
                                onPressed: () {
                                  ref.read(profileProvider.notifier).updateExperienceDescription(expId, oldDesc);
                                },
                              ),
                            ),
                          );
                        },
                  child: const Text('Apply Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStyleChip(String label, String currentSelected, Function(String) onSelected) {
    final bool isSelected = label == currentSelected;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onSelected: (_) => onSelected(label),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  void _showInlineAddExperienceDialog(BuildContext context, WidgetRef ref, StateSetter parentSetState) {
    final companyController = TextEditingController();
    final titleController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Work Experience'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: companyController,
                decoration: const InputDecoration(labelText: 'Company / Organization'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Job Title / Role'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durationController,
                decoration: const InputDecoration(labelText: 'Duration (e.g. 1 Year (2025))'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final company = companyController.text.trim();
                final title = titleController.text.trim();
                final duration = durationController.text.trim();
                if (company.isNotEmpty && title.isNotEmpty && duration.isNotEmpty) {
                  ref.read(profileProvider.notifier).addExperience(company, title, duration, "");
                  parentSetState(() {});
                }
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

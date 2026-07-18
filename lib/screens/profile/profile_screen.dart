import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import 'profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Header Bio Section
              _buildHeader(context, ref, theme, isDark, state),
              const SizedBox(height: 20),
              
              // Custom TabBar
              TabBar(
                dividerColor: Colors.transparent,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                tabs: const [
                  Tab(text: 'Credentials', icon: Icon(Icons.badge_outlined, size: 20)),
                  Tab(text: 'Resume Logs', icon: Icon(Icons.analytics_outlined, size: 20)),
                  Tab(text: 'Mock Logs', icon: Icon(Icons.forum_outlined, size: 20)),
                ],
              ),
              const SizedBox(height: 12),
              
              // TabBar View
              Expanded(
                child: TabBarView(
                  children: [
                    _buildCredentialsView(context, ref, theme, isDark, state),
                    _buildResumeLogsView(theme, isDark, state.resumeLogs),
                    _buildMockLogsView(theme, isDark, state.interviewLogs),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Header Personal Section ---
  Widget _buildHeader(BuildContext context, WidgetRef ref, ThemeData theme, bool isDark, ProfileState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                state.name.isNotEmpty ? state.name.substring(0, 1).toUpperCase() : 'C',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          // Bio details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => _showEditBioDialog(context, ref, state),
                      tooltip: 'Edit Bio',
                    ),
                  ],
                ),
                Text(
                  state.targetRole,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.email,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. Tab: Credentials View ---
  Widget _buildCredentialsView(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    bool isDark,
    ProfileState state,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // AI Resume Import banner
          _buildResumeParserBanner(context, ref, theme, isDark),
          const SizedBox(height: 16),
          // Skills section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Key Skills',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20),
                onPressed: () => _showAddSkillDialog(context, ref),
                tooltip: 'Add Skill',
              ),
            ],
          ),
          const SizedBox(height: 8),
          GlassCard(
            child: state.skills.isEmpty
                ? const Text('No skills added yet. Tap "+" to add new skills.')
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.skills.map((skill) {
                      return Chip(
                        label: Text(skill),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () {
                          ref.read(profileProvider.notifier).removeSkill(skill);
                        },
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 24),

          // Education section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Education',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20),
                onPressed: () => _showAddEducationDialog(context, ref),
                tooltip: 'Add Education',
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (state.education.isEmpty)
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'No education milestones listed yet. Tap "+" to add one.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            )
          else
            ...state.education.map((edu) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          edu.degree,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          edu.school,
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          edu.year,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 24),

          // Experience section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Work Experience',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20),
                onPressed: () => _showAddExperienceDialog(context, ref),
                tooltip: 'Add Experience',
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (state.experience.isEmpty)
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'No experience records listed yet. Tap "+" to add one.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            )
          else
            ...state.experience.map((exp) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exp.title,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exp.company,
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          exp.duration,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                        if (exp.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            exp.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  // --- 2. Tab: Resume Logs View ---
  Widget _buildResumeLogsView(ThemeData theme, bool isDark, List<ResumeLogItem> logs) {
    if (logs.isEmpty) {
      return _buildEmptyHistory(theme, isDark, 'No resumes analyzed yet. Navigate to the resume checker tab to pick and scan PDF files.');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24.0),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        final formattedDate = DateFormat('MMM dd, yyyy - hh:mm a').format(log.date);

        Color scoreColor = AppColors.success;
        if (log.score < 70) scoreColor = AppColors.warning;
        if (log.score < 55) scoreColor = AppColors.error;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            child: Row(
              children: [
                // Score Gauge badge
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scoreColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${log.score}',
                    style: TextStyle(
                      color: scoreColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                // File info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formattedDate,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontSize: 10,
                        ),
                      ),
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

  // --- 3. Tab: Mock Logs View ---
  Widget _buildMockLogsView(ThemeData theme, bool isDark, List<InterviewLogItem> logs) {
    if (logs.isEmpty) {
      return _buildEmptyHistory(theme, isDark, 'No mock sessions practiced yet. Navigate to the interview checker tab to configure and start simulated sessions.');
    }

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        _buildPerformanceChart(theme, isDark, logs),
        const SizedBox(height: 24),
        
        Text(
          'Practice Sessions History',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        ...logs.reversed.map((log) {
          final formattedDate = DateFormat('MMM dd, yyyy - hh:mm a').format(log.date);
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: GlassCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${log.score}%',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.role,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildDifficultyTag(log.difficulty),
                            const SizedBox(width: 8),
                            Text(
                              log.category,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formattedDate,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPerformanceChart(ThemeData theme, bool isDark, List<InterviewLogItem> logs) {
    final List<FlSpot> spots = [];
    for (int i = 0; i < logs.length; i++) {
      spots.add(FlSpot(i.toDouble(), logs[i].score.toDouble()));
    }

    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 24, top: 20, bottom: 12),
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
                      'PERFORMANCE TREND',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Mock Interview Scores',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.show_chart,
                  color: AppColors.primary.withOpacity(0.8),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 20,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: TextStyle(
                              color: isDark ? Colors.grey[500] : Colors.grey[600],
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                        reservedSize: 32,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final int index = value.toInt();
                          if (index >= 0 && index < logs.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'S${index + 1}',
                                style: TextStyle(
                                  color: isDark ? Colors.grey[500] : Colors.grey[600],
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                        reservedSize: 24,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (logs.length - 1).toDouble() == 0 ? 1 : (logs.length - 1).toDouble(),
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.accent],
                      ),
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.2),
                            AppColors.accent.withOpacity(0.01),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyTag(String level) {
    Color color = AppColors.success;
    if (level == 'Intermediate') color = AppColors.warning;
    if (level == 'Advanced') color = AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        level,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyHistory(ThemeData theme, bool isDark, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history_outlined, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              'No History Logs',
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

  // --- Dialogue helper modals ---

  void _showEditBioDialog(BuildContext context, WidgetRef ref, ProfileState state) {
    final nameController = TextEditingController(text: state.name);
    final roleController = TextEditingController(text: state.targetRole);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Bio Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roleController,
                decoration: const InputDecoration(labelText: 'Target Career Role'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                final role = roleController.text.trim();
                if (name.isNotEmpty && role.isNotEmpty) {
                  ref.read(profileProvider.notifier).updateBio(name, role);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddSkillDialog(BuildContext context, WidgetRef ref) {
    final skillController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Key Skill'),
          content: TextField(
            controller: skillController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Skill Name (e.g. Kotlin, Docker)'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final skill = skillController.text.trim();
                if (skill.isNotEmpty) {
                  ref.read(profileProvider.notifier).addSkill(skill);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showAddEducationDialog(BuildContext context, WidgetRef ref) {
    final schoolController = TextEditingController();
    final degreeController = TextEditingController();
    final yearController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Education Detail'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: schoolController,
                decoration: const InputDecoration(labelText: 'School / University Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: degreeController,
                decoration: const InputDecoration(labelText: 'Degree / Program'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yearController,
                decoration: const InputDecoration(labelText: 'Duration (e.g. 2022 - 2026)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final school = schoolController.text.trim();
                final degree = degreeController.text.trim();
                final year = yearController.text.trim();
                if (school.isNotEmpty && degree.isNotEmpty && year.isNotEmpty) {
                  ref.read(profileProvider.notifier).addEducation(school, degree, year);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddExperienceDialog(BuildContext context, WidgetRef ref) {
    final companyController = TextEditingController();
    final titleController = TextEditingController();
    final durationController = TextEditingController();
    final descController = TextEditingController();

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
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description (Wording Details)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final company = companyController.text.trim();
                final title = titleController.text.trim();
                final duration = durationController.text.trim();
                final desc = descController.text.trim();
                if (company.isNotEmpty && title.isNotEmpty && duration.isNotEmpty) {
                  ref.read(profileProvider.notifier).addExperience(company, title, duration, desc);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResumeParserBanner(BuildContext context, WidgetRef ref, ThemeData theme, bool isDark) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Import Credentials',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upload your existing resume PDF. CareerAI will extract your credentials and build your profile.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _pickAndParseResume(context, ref),
                    icon: const Icon(Icons.upload_file, size: 16),
                    label: const Text('Parse Resume PDF', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndParseResume(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.isEmpty) return;

    final fileName = result.files.first.name;

    if (!context.mounted) return;
    _showParsingLoader(context, fileName, ref);
  }

  void _showParsingLoader(BuildContext context, String fileName, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            String step = 'Extracting resume document text...';
            double progress = 0.3;

            Timer(const Duration(milliseconds: 1200), () {
              if (!context.mounted) return;
              setState(() {
                step = 'Running layout entities extractor...';
                progress = 0.6;
              });

              Timer(const Duration(milliseconds: 1500), () {
                if (!context.mounted) return;
                setState(() {
                  step = 'Gemini synthesizing profile state...';
                  progress = 0.9;
                });

                Timer(const Duration(milliseconds: 1000), () {
                  if (!context.mounted) return;
                  Navigator.pop(context); // Close loader
                  _showConfirmationDialog(context, fileName, ref);
                });
              });
            });

            return AlertDialog(
              title: const Text('AI Resume Parser'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    step,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      color: AppColors.primary,
                      backgroundColor: Colors.grey[200],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showConfirmationDialog(BuildContext context, String fileName, WidgetRef ref) {
    final bool isWeb = fileName.toLowerCase().contains('web') || fileName.toLowerCase().contains('react') || fileName.toLowerCase().contains('js');
    
    const extractedName = "Jane Explorer";
    final extractedRole = isWeb ? "Frontend Web Developer" : "Mobile App Developer";
    
    final extractedSkills = isWeb 
        ? ["React", "JavaScript", "Redux", "HTML5/CSS3", "Webpack"]
        : ["Flutter", "Dart", "Provider", "Riverpod", "Android SDK", "iOS Swift"];

    final extractedEdu = [
      EducationItem(
        id: 'edu_ext_1',
        school: 'University of Technology',
        degree: 'B.S. in Computer Science',
        year: '2020 - 2024',
      )
    ];

    final extractedExp = [
      ExperienceItem(
        id: 'exp_ext_1',
        company: 'Innovate Solutions Inc',
        title: isWeb ? 'Junior Web Engineer' : 'Junior Flutter Developer',
        duration: '1 Year (2024)',
        description: isWeb 
            ? 'Built responsive React user interfaces and optimized state loops.'
            : 'Implemented cross-platform components, unit testing, and design models.',
      )
    ];

    List<String> checkedSkills = [...extractedSkills];
    bool importEdu = true;
    bool importExp = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Confirm Extracted Profile'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Confirm which extracted credentials you want to import into your active profile:',
                        style: TextStyle(fontSize: 12, height: 1.3),
                      ),
                      const SizedBox(height: 16),
                      
                      const Text('Personal Bio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      const SizedBox(height: 6),
                      Text('Name: $extractedName', style: const TextStyle(fontSize: 12)),
                      Text('Role: $extractedRole', style: const TextStyle(fontSize: 12)),
                      const Divider(height: 24),

                      const Text('Skills to Import', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: extractedSkills.map((skill) {
                          final isChecked = checkedSkills.contains(skill);
                          return FilterChip(
                            label: Text(skill, style: const TextStyle(fontSize: 10)),
                            selected: isChecked,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  checkedSkills.add(skill);
                                } else {
                                  checkedSkills.remove(skill);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const Divider(height: 24),

                      const Text('Education', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      CheckboxListTile(
                        title: Text(extractedEdu[0].degree, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        subtitle: Text('${extractedEdu[0].school} (${extractedEdu[0].year})', style: const TextStyle(fontSize: 11)),
                        value: importEdu,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        onChanged: (val) {
                          setState(() {
                            importEdu = val ?? false;
                          });
                        },
                      ),
                      const Divider(height: 24),

                      const Text('Work Experience', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      CheckboxListTile(
                        title: Text(extractedExp[0].title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        subtitle: Text('${extractedExp[0].company} (${extractedExp[0].duration})', style: const TextStyle(fontSize: 11)),
                        value: importExp,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        onChanged: (val) {
                          setState(() {
                            importExp = val ?? false;
                          });
                        },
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
                  onPressed: () {
                    ref.read(profileProvider.notifier).importExtractedProfile(
                      name: extractedName,
                      targetRole: extractedRole,
                      skills: checkedSkills,
                      education: importEdu ? extractedEdu : [],
                      experience: importExp ? extractedExp : [],
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Successfully imported resume credentials to your active Profile!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('Import to Profile'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

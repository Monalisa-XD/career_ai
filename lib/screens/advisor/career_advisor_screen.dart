import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../profile/profile_provider.dart';

class CareerAdvisorScreen extends ConsumerStatefulWidget {
  const CareerAdvisorScreen({super.key});

  @override
  ConsumerState<CareerAdvisorScreen> createState() => _CareerAdvisorScreenState();
}

class _CareerAdvisorScreenState extends ConsumerState<CareerAdvisorScreen> with SingleTickerProviderStateMixin {
  bool _isScanning = false;
  bool _showReport = false;
  String _scanPhase = '';
  
  late AnimationController _pulseController;
  Timer? _scanTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanTimer?.cancel();
    super.dispose();
  }

  void _runPortfolioAnalysis() {
    _scanTimer?.cancel();
    setState(() {
      _isScanning = true;
      _showReport = false;
      _scanPhase = 'Extracting skills catalog & experiences log...';
    });
    _pulseController.repeat();

    // Loader Phase 1
    _scanTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _scanPhase = 'Matching profile credentials with market demand...';
      });

      // Loader Phase 2
      _scanTimer = Timer(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _scanPhase = 'Mapping optimal career pathway trajectories...';
        });

        // Loader Phase 3
        _scanTimer = Timer(const Duration(milliseconds: 1200), () {
          if (!mounted) return;
          setState(() {
            _isScanning = false;
            _showReport = true;
          });
          _pulseController.stop();
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Dynamically calculate recommended career based on profile skills
    final hasFlutter = profile.skills.any((s) => s.toLowerCase().contains('flutter') || s.toLowerCase().contains('dart'));
    final hasReact = profile.skills.any((s) => s.toLowerCase().contains('react') || s.toLowerCase().contains('javascript') || s.toLowerCase().contains('js'));

    String primaryRole = 'Full Stack Developer';
    String roadmapId = 'fullstack';
    List<String> missingSkills = ['Docker', 'AWS Cloud', 'Kubernetes', 'GraphQL'];
    double fitScore = 0.76;

    if (hasFlutter) {
      primaryRole = 'Mobile Platform Architect';
      roadmapId = 'flutter';
      missingSkills = ['BLoC State Management', 'Codemagic CI/CD', 'Platform Channels', 'Unit Testing'];
      fitScore = 0.94;
    } else if (hasReact) {
      primaryRole = 'Frontend Systems Engineer';
      roadmapId = 'react';
      missingSkills = ['Redux Toolkit', 'Next.js SSR', 'TypeScript', 'Web Workers'];
      fitScore = 0.88;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Career Advisor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_isScanning && !_showReport) ...[
                _buildIntroView(theme, isDark),
              ] else if (_isScanning) ...[
                _buildScanningView(theme, isDark),
              ] else if (_showReport) ...[
                _buildReportView(theme, isDark, primaryRole, roadmapId, missingSkills, fitScore),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // --- Intro View Layout ---
  Widget _buildIntroView(ThemeData theme, bool isDark) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.psychology_outlined,
            size: 80,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Interactive Career Advisor',
          textAlign: TextAlign.center,
          style: theme.textTheme.displayMedium?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Our AI matches your registered skills, university certifications, and internships against standard tech profiles to suggest your ideal pathway and map details on how to get hired.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 48),
        GradientButton(
          onPressed: _runPortfolioAnalysis,
          text: 'Analyze My Portfolio',
        ),
      ],
    );
  }

  // --- Scanning Radar Loader Layout ---
  Widget _buildScanningView(ThemeData theme, bool isDark) {
    return Column(
      children: [
        const SizedBox(height: 60),
        // Pulsing Radar scan
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = 1.0 + (0.5 * _pulseController.value);
            final opacity = 1.0 - _pulseController.value;

            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withOpacity(opacity),
                      width: 4,
                    ),
                  ),
                  transform: Matrix4.identity()..scale(scale),
                ),
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.radar_outlined,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 48),
        Text(
          'BRAINSTORMING PATHWAYS',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _scanPhase,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 120,
          child: LinearProgressIndicator(
            color: AppColors.primary,
            backgroundColor: isDark ? Colors.grey[850] : Colors.grey[200],
          ),
        ),
      ],
    );
  }

  // --- Report Results Layout ---
  Widget _buildReportView(
    ThemeData theme,
    bool isDark,
    String primaryRole,
    String roadmapId,
    List<String> missingSkills,
    double fitScore,
  ) {
    final profile = ref.watch(profileProvider);
    final overallPercentage = (fitScore * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top score board
        GlassCard(
          child: Row(
            children: [
              // Compatibility dial circle
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withOpacity(0.1),
                  border: Border.all(color: AppColors.success.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    '$overallPercentage%',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Suggestions Role
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI RECOMMENDED ROLE',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      primaryRole,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Excellent compatibility fit based on your Flutter/Intern experiences.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Dimensions scoring list
        Text(
          'Competency Breakdown',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _buildDimensionBar(theme, isDark, 'Coding & Language Patterns', 0.92),
        _buildDimensionBar(theme, isDark, 'Systems Architecture Design', 0.70),
        _buildDimensionBar(theme, isDark, 'CI/CD Pipelines & DevOps', 0.55),
        _buildDimensionBar(theme, isDark, 'Database & Data Storage', 0.74),
        const SizedBox(height: 24),

        // Missing Skills check lists
        Text(
          'Missing Core Skill Goals',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Acquire these additional technical skills to align with competitive industry profiles.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 12),
        ...missingSkills.map((skill) {
          final alreadyHas = profile.skills.contains(skill);
          return Card(
            elevation: 0,
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    skill,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (alreadyHas)
                    const Icon(Icons.check_circle_outline, color: AppColors.success, size: 20)
                  else
                    TextButton.icon(
                      onPressed: () {
                        ref.read(profileProvider.notifier).addSkill(skill);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added "$skill" to profile goals!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 14),
                      label: const Text('Add Goal', style: TextStyle(fontSize: 11)),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 32),

        // Launch Roadmaps button
        GradientButton(
          onPressed: () {
            context.go('/roadmaps/$roadmapId');
          },
          text: 'Explore Detailed Career Roadmap',
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() {
            _showReport = false;
          }),
          child: const Text('Re-Analyze Profile'),
        ),
      ],
    );
  }

  Widget _buildDimensionBar(ThemeData theme, bool isDark, String title, double score) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: theme.textTheme.bodySmall),
              Text(
                '${(score * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score,
              minHeight: 5,
              color: AppColors.primary,
              backgroundColor: isDark ? Colors.grey[850] : Colors.grey[200],
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  String _activeChartTab = 'Weekly'; // 'Weekly' | 'Monthly' | 'Yearly'
  int _activeActivityIndex = -1;
  
  // Goals completion state
  final List<Map<String, dynamic>> _goals = [
    {'title': 'Complete 2 Mock Interviews', 'isCompleted': false},
    {'title': 'Improve ATS by 5%', 'isCompleted': true},
    {'title': 'Complete Java Lesson', 'isCompleted': true},
    {'title': 'Generate Cover Letter', 'isCompleted': false},
  ];

  // Saved bookmark states for jobs
  final Set<int> _bookmarkedJobs = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Premium Welcome Header
              _buildPremiumHeader(context, theme, isDark),
              const SizedBox(height: 24),

              // 2. Interactive Goals Progress Widget
              _buildGoalsProgressWidget(theme, isDark),
              const SizedBox(height: 24),

              // 3. ATS score and Interview summary cards (Responsive Grid)
              isTablet
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPremiumAtsCard(context, theme, isDark)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildPremiumInterviewCard(context, theme, isDark)),
                      ],
                    )
                  : Column(
                      children: [
                        _buildPremiumAtsCard(context, theme, isDark),
                        const SizedBox(height: 16),
                        _buildPremiumInterviewCard(context, theme, isDark),
                      ],
                    ),
              const SizedBox(height: 24),

              // 4. Continue Learning Widget
              _buildContinueLearningWidget(context, theme, isDark),
              const SizedBox(height: 24),

              // 5. Weekly Practice Analytics Chart
              _buildPremiumAnalyticsChartCard(theme, isDark),
              const SizedBox(height: 24),

              // 6. Resume Health Widget
              _buildResumeHealthWidget(theme, isDark),
              const SizedBox(height: 24),

              // 7. Career Progress Analytics Card
              _buildCareerProgressCard(theme, isDark),
              const SizedBox(height: 24),

              // 8. Upcoming Interviews
              _buildUpcomingInterviews(context, theme, isDark),
              const SizedBox(height: 24),

              // 9. Quick Preparation Grid
              _buildPremiumQuickActions(context, theme, isDark),
              const SizedBox(height: 24),

              // 10. AI Cover Letter Flagship Banner
              _buildFlagshipCoverLetterBanner(context, theme, isDark),
              const SizedBox(height: 24),

              // 11. Horizontally Scrollable Recommended Jobs
              _buildRecommendedJobs(theme, isDark),
              const SizedBox(height: 24),

              // 12. Dynamic AI Insights
              _buildAiInsightsWidget(theme, isDark),
              const SizedBox(height: 24),

              // 13. Daily AI Career Tip
              _buildDailyAiTip(theme, isDark),
              const SizedBox(height: 24),

              // 14. Achievements Badge Section
              _buildAchievementsSection(theme, isDark),
              const SizedBox(height: 24),

              // 15. Recent Activity Timeline
              _buildActivityTimeline(theme, isDark),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // --- 1. Premium Welcome Header ---
  Widget _buildPremiumHeader(BuildContext context, ThemeData theme, bool isDark) {
    return Row(
      children: [
        // Glowing Avatar
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF7C4DFF), Color(0xFF22D3EE)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C4DFF).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(3.0),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF161B2F),
              ),
              child: const Center(
                child: Text(
                  'M',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Title Typography
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning, Monalisa 👋',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ready to achieve your next career milestone?',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFFA1A1AA),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        // Header Controls
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Notification Trigger
            _buildHeaderCircleButton(
              icon: Icons.notifications_none_outlined,
              isDark: isDark,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No new alerts. Your resume was checked 2 hours ago.'),
                    backgroundColor: Color(0xFF161B2F),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            // Settings/Theme snaps
            _buildHeaderCircleButton(
              icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              isDark: isDark,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Theme adjustments are saved locally for consistency.'),
                    backgroundColor: Color(0xFF161B2F),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderCircleButton({
    required IconData icon,
    required bool isDark,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF161B2F),
        border: Border.all(
          color: const Color(0xFF2E354F),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  // --- 2. Goals Progress Widget ---
  Widget _buildGoalsProgressWidget(ThemeData theme, bool isDark) {
    final completedCount = _goals.where((g) => g['isCompleted']).length;
    final percent = _goals.isEmpty ? 0.0 : completedCount / _goals.length;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TODAY'S PATHWAY GOALS",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF22D3EE),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(percent * 100).round()}% Completed Tasks',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF22D3EE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$completedCount/${_goals.length} Done',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF22D3EE),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              color: const Color(0xFF22D3EE),
              backgroundColor: const Color(0xFF2E354F),
            ),
          ),
          const SizedBox(height: 16),
          // Checkboxes list
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _goals.length,
            itemBuilder: (context, index) {
              final goal = _goals[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: goal['isCompleted'],
                        activeColor: const Color(0xFF22D3EE),
                        side: const BorderSide(color: Color(0xFF2E354F)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        onChanged: (val) {
                          setState(() {
                            _goals[index]['isCompleted'] = val ?? false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        goal['title'],
                        style: TextStyle(
                          fontSize: 13,
                          color: goal['isCompleted'] ? const Color(0xFFA1A1AA) : Colors.white,
                          decoration: goal['isCompleted'] ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // Quote Container
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF7C4DFF).withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF7C4DFF).withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.format_quote, color: Color(0xFF7C4DFF), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '"Continuous improvement is better than delayed perfection."',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFA1A1AA),
                      fontStyle: FontStyle.italic,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Premium ATS Resume Card ---
  Widget _buildPremiumAtsCard(BuildContext context, ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.analytics_outlined, color: Color(0xFF10B981), size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'ATS Resume',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              const Text(
                'v2.4',
                style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 90,
                  height: 90,
                  child: CircularProgressIndicator(
                    value: 0.78,
                    strokeWidth: 8,
                    color: const Color(0xFF10B981),
                    backgroundColor: const Color(0xFF2E354F),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '78',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'Score',
                      style: TextStyle(fontSize: 9, color: const Color(0xFF10B981).withOpacity(0.8), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Health metadata
          _buildMetaRow('File Name', 'resume_v2.pdf'),
          _buildMetaRow('Match Level', '86%', valColor: const Color(0xFF10B981)),
          _buildMetaRow('Scan Date', 'Jul 18, 2026'),
          _buildMetaRow('Health Status', 'Great', valColor: const Color(0xFF10B981)),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF2E354F)),
          const SizedBox(height: 8),
          const Text(
            'IMPROVEMENT TIP',
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFEF4444), letterSpacing: 0.8),
          ),
          const SizedBox(height: 4),
          const Text(
            'Missing 4 keywords including "Kubernetes" and "System Design". Consider adding KPI metrics inside your roles.',
            style: TextStyle(fontSize: 11, color: Color(0xFFA1A1AA), height: 1.3),
          ),
          const SizedBox(height: 16),
          // Actions Buttons Row
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.go('/resumes'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF2E354F)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Report', style: TextStyle(fontSize: 11, color: Colors.white)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => context.go('/resume-builder'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C4DFF),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Improve', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String value, {Color? valColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 11)),
          Text(value, style: TextStyle(color: valColor ?? Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // --- 4. Premium Mock Interview Card ---
  Widget _buildPremiumInterviewCard(BuildContext context, ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C4DFF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.forum_outlined, color: Color(0xFF7C4DFF), size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Mock Practice',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              const Icon(Icons.trending_up, color: Color(0xFF10B981), size: 18),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '14 Runs',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  'Completed sessions',
                  style: TextStyle(fontSize: 9, color: const Color(0xFF7C4DFF).withOpacity(0.8), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Scores sub-categories
          _buildMiniScoreTracker('Technical Skill', 0.84, '84%'),
          _buildMiniScoreTracker('HR Alignment', 0.88, '88%'),
          _buildMiniScoreTracker('Communication', 0.90, '90%'),
          _buildMiniScoreTracker('Problem Solving', 0.82, '82%'),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF2E354F)),
          const SizedBox(height: 8),
          _buildMetaRow('AI Rating', 'Solid Practitioner', valColor: const Color(0xFF22D3EE)),
          _buildMetaRow('Latest Date', 'Jul 17, 2026'),
          const SizedBox(height: 16),
          // Actions
          ElevatedButton.icon(
            onPressed: () => context.go('/interviews'),
            icon: const Icon(Icons.play_arrow_outlined, size: 16, color: Colors.white),
            label: const Text('Practice Again', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF161B2F),
              side: const BorderSide(color: Color(0xFF2E354F)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniScoreTracker(String title, double progress, String score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 10)),
              Text(score, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              color: const Color(0xFF7C4DFF),
              backgroundColor: const Color(0xFF2E354F),
            ),
          ),
        ],
      ),
    );
  }

  // --- 5. Continue Learning Widget ---
  Widget _buildContinueLearningWidget(BuildContext context, ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22D3EE).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.school_outlined, color: Color(0xFF22D3EE), size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Continue Learning',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              const Text(
                '2 hours ago',
                style: TextStyle(fontSize: 11, color: Color(0xFFA1A1AA)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Flutter Mobile Engineering Track',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            'Current Lesson: Riverpod State Architecture',
            style: TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Track progress', style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 10)),
                        Text('65%', style: TextStyle(color: Color(0xFF22D3EE), fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: const LinearProgressIndicator(
                        value: 0.65,
                        minHeight: 4,
                        color: Color(0xFF22D3EE),
                        backgroundColor: Color(0xFF2E354F),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              ElevatedButton(
                onPressed: () => context.go('/roadmaps'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C4DFF),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  'Resume (15m)',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 6. Weekly Practice Analytics Chart ---
  Widget _buildPremiumAnalyticsChartCard(ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PRACTICE METRICS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7C4DFF),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Practice Time History',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              // Segmented Toggle buttons
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF161B2F),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2E354F)),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  children: ['Weekly', 'Monthly', 'Yearly'].map((tab) {
                    final isSelected = _activeChartTab == tab;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _activeChartTab = tab;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF7C4DFF) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tab,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : const Color(0xFFA1A1AA),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Chart Widget
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF161B2F),
                    tooltipBorder: const BorderSide(color: Color(0xFF2E354F)),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.round()} mins',
                        const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        const style = TextStyle(color: Color(0xFFA1A1AA), fontWeight: FontWeight.bold, fontSize: 10);
                        Widget text;
                        switch (value.toInt()) {
                          case 0: text = const Text('M', style: style); break;
                          case 1: text = const Text('T', style: style); break;
                          case 2: text = const Text('W', style: style); break;
                          case 3: text = const Text('T', style: style); break;
                          case 4: text = const Text('F', style: style); break;
                          case 5: text = const Text('S', style: style); break;
                          case 6: text = const Text('S', style: style); break;
                          default: text = const Text('', style: style); break;
                        }
                        return SideTitleWidget(axisSide: meta.axisSide, space: 6, child: text);
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeHighlightedBarGroup(0, 35, false),
                  _makeHighlightedBarGroup(1, 45, false),
                  _makeHighlightedBarGroup(2, 20, false),
                  _makeHighlightedBarGroup(3, 85, true), // Today
                  _makeHighlightedBarGroup(4, 60, false),
                  _makeHighlightedBarGroup(5, 10, false),
                  _makeHighlightedBarGroup(6, 40, false),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Analytics highlights row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetricSubItem('Avg Practice', '32 mins'),
              _buildMetricSubItem('Longest Session', '54 mins'),
              _buildMetricSubItem('Total Practice', '180 mins'),
              _buildMetricSubItem('Growth %', '+15% vs LW', valColor: const Color(0xFF10B981)),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeHighlightedBarGroup(int x, double y, bool isToday) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: isToday
              ? const LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF3B82F6)])
              : const LinearGradient(colors: [Color(0xFF7C4DFF), Color(0xFF8B5CF6)]),
          width: 14,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricSubItem(String label, String value, {Color? valColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 9)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: valColor ?? Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // --- 7. Resume Health Widget ---
  Widget _buildResumeHealthWidget(ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'RESUME HEALTH CHECK',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEF4444),
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Critical Warnings',
                  style: TextStyle(fontSize: 9, color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Formatting & Grammar Scanner',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildHealthProgressIndicator('Grammar', 0.95)),
              const SizedBox(width: 12),
              Expanded(child: _buildHealthProgressIndicator('Format', 0.90)),
              const SizedBox(width: 12),
              Expanded(child: _buildHealthProgressIndicator('Keywords', 0.80)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildHealthProgressIndicator('Projects', 0.85)),
              const SizedBox(width: 12),
              Expanded(child: _buildHealthProgressIndicator('Education', 1.0)),
              const SizedBox(width: 12),
              Expanded(child: _buildHealthProgressIndicator('Experience', 0.95)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF2E354F)),
          const SizedBox(height: 8),
          _buildHealthBullet('Consider formatting experiences with metrics-driven lists.'),
          _buildHealthBullet('Remove generic keywords like "Dynamic self-starter".'),
        ],
      ),
    );
  }

  Widget _buildHealthProgressIndicator(String name, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontSize: 9, color: Color(0xFFA1A1AA))),
            Text('${(value * 100).round()}%', style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 4,
            color: value >= 0.90 ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            backgroundColor: const Color(0xFF2E354F),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthBullet(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.arrow_right, color: Color(0xFFEF4444), size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(tip, style: const TextStyle(fontSize: 11, color: Color(0xFFA1A1AA)))),
        ],
      ),
    );
  }

  // --- 8. Career Progress Analytics Card ---
  Widget _buildCareerProgressCard(ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CAREER PROGRESS INDEX',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF22D3EE),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your Readiness Overview',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                _buildSmallLabelValuePair('Profile Completion', '85%'),
                _buildSmallLabelValuePair('Resume Health Index', '90%'),
                _buildSmallLabelValuePair('Completed Projects', '4 / 5'),
                _buildSmallLabelValuePair('Unlocked Credentials', '2 Badges'),
                _buildSmallLabelValuePair('Interview Readiness', '88%'),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Circular Progress Score ring
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: CircularProgressIndicator(
                  value: 0.84,
                  strokeWidth: 10,
                  color: const Color(0xFF22D3EE),
                  backgroundColor: const Color(0xFF2E354F),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '840',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -0.5),
                  ),
                  Text(
                    'out of 1000',
                    style: TextStyle(fontSize: 8, color: const Color(0xFFA1A1AA).withOpacity(0.8)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallLabelValuePair(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Color(0xFF22D3EE), size: 12),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFFA1A1AA)))),
          Text(val, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  // --- 9. Upcoming Interviews ---
  Widget _buildUpcomingInterviews(BuildContext context, ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFF59E0B)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF4444).withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: Colors.white, size: 18),
                    SizedBox(width: 10),
                    Text(
                      'UPCOMING INTERVIEW CRASH WARNING',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.8),
                    ),
                  ],
                ),
                Text(
                  'Live session',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Stripe Software Engineer (Mobile Frameworks)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tomorrow, Jul 19 at 10:30 AM (In 16 hours)',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.go('/interviews'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFEF4444),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text(
                      'Prepare Sandbox',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Starting meeting lobby. Connect when active.'),
                        backgroundColor: Color(0xFFEF4444),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'Join Lobby',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- 10. Premium Quick Actions Grid ---
  Widget _buildPremiumQuickActions(BuildContext context, ThemeData theme, bool isDark) {
    final actions = [
      _QuickActionItem(
        icon: Icons.map_outlined,
        color: const Color(0xFF8B5CF6),
        title: 'Roadmaps',
        description: 'Guided tech paths',
        route: '/roadmaps',
      ),
      _QuickActionItem(
        icon: Icons.history_edu_outlined,
        color: const Color(0xFF7C4DFF),
        title: 'Resume Builder',
        description: 'Build PDF resume',
        route: '/resume-builder',
      ),
      _QuickActionItem(
        icon: Icons.psychology_outlined,
        color: const Color(0xFF22D3EE),
        title: 'AI Advisor',
        description: 'Explore pathways',
        route: '/career-advisor',
      ),
      _QuickActionItem(
        icon: Icons.bookmark_border_outlined,
        color: const Color(0xFFF59E0B),
        title: 'Saved Tracker',
        description: 'Bookmarks',
        route: '/bookmarks',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Preparation Sandbox',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.35,
          children: actions.map((action) {
            return GlassCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    context.go(action.route);
                  },
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: action.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: action.color.withOpacity(0.3)),
                              ),
                              child: Icon(action.icon, color: action.color, size: 22),
                            ),
                            const Icon(Icons.arrow_forward, color: Color(0xFFA1A1AA), size: 14),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          action.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          action.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // --- 11. Flagship Cover Letter Banner ---
  Widget _buildFlagshipCoverLetterBanner(BuildContext context, ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C4DFF), Color(0xFF22D3EE)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/cover-letter'),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'NEW FLAGSHIP FEATURE',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'AI Cover Letter Generator',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Create a professional ATS-friendly cover letter instantly using AI. Match credentials to roles in seconds.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- 12. Recommended Jobs Horizontal Slider ---
  Widget _buildRecommendedJobs(ThemeData theme, bool isDark) {
    final List<Map<String, dynamic>> jobs = [
      {
        'id': 1,
        'company': 'Google',
        'role': 'Senior Flutter Engineer',
        'location': 'Mountain View, CA',
        'salary': '\$180k - \$240k',
        'experience': '5+ Years',
        'type': 'Hybrid',
        'match': '94%',
      },
      {
        'id': 2,
        'company': 'Stripe',
        'role': 'Mobile UI Developer',
        'location': 'San Francisco, CA',
        'salary': '\$160k - \$210k',
        'experience': '3+ Years',
        'type': 'Remote',
        'match': '88%',
      },
      {
        'id': 3,
        'company': 'Notion',
        'role': 'Product Engineer (Flutter)',
        'location': 'New York, NY',
        'salary': '\$150k - \$190k',
        'experience': '4+ Years',
        'type': 'Remote',
        'match': '82%',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Recommended Opportunities',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 195,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              final isBookmarked = _bookmarkedJobs.contains(job['id']);
              
              return Container(
                width: 280,
                margin: const EdgeInsets.only(right: 16),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job['company'],
                                  style: const TextStyle(color: Color(0xFF22D3EE), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  job['role'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                              color: isBookmarked ? const Color(0xFFF59E0B) : const Color(0xFFA1A1AA),
                              size: 18,
                            ),
                            onPressed: () {
                              setState(() {
                                if (isBookmarked) {
                                  _bookmarkedJobs.remove(job['id']);
                                } else {
                                  _bookmarkedJobs.add(job['id']);
                                }
                              });
                            },
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _buildJobTag(job['type']),
                                _buildJobTag(job['experience']),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Match: ${job['match']}',
                            style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            job['salary'],
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Easy Applied to ${job['company']}! Profile sent.'),
                                  backgroundColor: const Color(0xFF10B981),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C4DFF),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Apply', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildJobTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF161B2F),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF2E354F)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 9),
      ),
    );
  }

  // --- 13. Dynamic AI Insights ---
  Widget _buildAiInsightsWidget(ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF22D3EE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.insights, color: Color(0xFF22D3EE), size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI Skill Insights',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInsightBullet('Improve communication skills: Standardize your STAR answers in practice modes.'),
          _buildInsightBullet('Add Kubernetes and Docker to your resume: Currently missing from scanner matches.'),
          _buildInsightBullet('Practice daily coding: Focus on Binary Trees and Graph traversals.'),
        ],
      ),
    );
  }

  Widget _buildInsightBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.arrow_forward_ios, color: Color(0xFF22D3EE), size: 12),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Color(0xFFA1A1AA), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // --- 14. Daily AI Career Tip ---
  Widget _buildDailyAiTip(ThemeData theme, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Color(0xFFF59E0B), size: 18),
              SizedBox(width: 8),
              Text(
                'DAILY CAREER TIP',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFF59E0B), letterSpacing: 0.8),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Ensure your resume includes metrics-driven accomplishments. Rather than writing "Responsible for application performance", try writing "Optimized load latencies by 35% using lazy-loading bundles".',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFFA1A1AA),
              height: 1.4,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // --- 15. Achievements Section ---
  Widget _buildAchievementsSection(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Unlocked Milestones Badges',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildBadge('Resume Master', Icons.assignment_turned_in, Colors.amber, true),
            _buildBadge('ATS Expert', Icons.verified_user, Colors.blue, true),
            _buildBadge('Interview Champ', Icons.emoji_events, Colors.grey, false),
            _buildBadge('Java Explorer', Icons.integration_instructions, Colors.grey, false),
            _buildBadge('Consistency', Icons.calendar_today, Colors.grey, false),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(String label, IconData icon, Color color, bool isUnlocked) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isUnlocked ? color.withOpacity(0.1) : const Color(0xFF161B2F),
            border: Border.all(
              color: isUnlocked ? color.withOpacity(0.4) : const Color(0xFF2E354F),
            ),
          ),
          child: Icon(
            icon,
            color: isUnlocked ? color : const Color(0xFFA1A1AA).withOpacity(0.4),
            size: 20,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: isUnlocked ? Colors.white : const Color(0xFFA1A1AA).withOpacity(0.6),
            fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // --- 16. Recent Activity Timeline ---
  Widget _buildActivityTimeline(ThemeData theme, bool isDark) {
    final activities = [
      {'title': 'Resume Uploaded', 'desc': 'Analyzed resume_v2.pdf with score 78/100', 'time': '2 hours ago', 'icon': Icons.upload_file},
      {'title': 'Interview Completed', 'desc': 'Practiced Flutter Tech mock session. Rating: 84%', 'time': 'Yesterday', 'icon': Icons.forum},
      {'title': 'Roadmap Started', 'desc': 'Began Flutter track module checkpoints', 'time': 'Jul 15, 2026', 'icon': Icons.map},
      {'title': 'ATS Score Improved', 'desc': 'Increased score from 70 to 78 by editing wording', 'time': 'Jul 14, 2026', 'icon': Icons.trending_up},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Recent Activity History',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: activities.length,
          itemBuilder: (context, index) {
            final act = activities[index];
            final isHovered = _activeActivityIndex == index;

            return MouseRegion(
              onEnter: (_) => setState(() => _activeActivityIndex = index),
              onExit: (_) => setState(() => _activeActivityIndex = -1),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C4DFF).withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(act['icon'] as IconData, color: const Color(0xFF7C4DFF), size: 16),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              act['title'] as String,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              act['desc'] as String,
                              style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        act['time'] as String,
                        style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionItem {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String route;

  _QuickActionItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.route,
  });
}

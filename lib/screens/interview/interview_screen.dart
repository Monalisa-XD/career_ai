import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import 'interview_provider.dart';
import '../bookmark/bookmark_provider.dart';

class InterviewScreen extends ConsumerStatefulWidget {
  const InterviewScreen({super.key});

  @override
  ConsumerState<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends ConsumerState<InterviewScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _answerController = TextEditingController();
  final _scrollController = ScrollController();
  
  String _selectedRole = 'Flutter Developer';
  String _selectedDifficulty = 'Intermediate';
  String _selectedCategory = 'Technical';

  // Audio Helper State
  late FlutterTts _flutterTts;
  late AnimationController _soundwaveController;
  bool _isVoiceMode = false;
  bool _isListening = false;
  String? _currentlySpeakingText;
  String _listeningTranscript = '';
  int _transcriptionWordIndex = 0;
  List<String> _currentOptimalTokens = [];
  Timer? _transcriptionTimer;

  final List<String> _roles = [
    'Flutter Developer',
    'React Developer',
    'Java Developer',
    'Python Developer',
    'Full Stack Developer',
  ];

  final List<String> _difficulties = ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> _categories = ['Technical', 'HR'];

  @override
  void initState() {
    super.initState();
    _initTts();
    _soundwaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  void _initTts() {
    _flutterTts = FlutterTts();
    _flutterTts.setCompletionHandler(() {
      setState(() {
        _currentlySpeakingText = null;
        _soundwaveController.stop();
      });
    });
    _flutterTts.setErrorHandler((msg) {
      setState(() {
        _currentlySpeakingText = null;
        _soundwaveController.stop();
      });
    });
  }

  Future<void> _speak(String text) async {
    if (_currentlySpeakingText == text) {
      await _flutterTts.stop();
      setState(() {
        _currentlySpeakingText = null;
        _soundwaveController.stop();
      });
      return;
    }

    await _flutterTts.stop();
    setState(() {
      _currentlySpeakingText = text;
      _soundwaveController.repeat(reverse: true);
    });
    await _flutterTts.speak(text);
  }

  Future<void> _stopSpeaking() async {
    await _flutterTts.stop();
    setState(() {
      _currentlySpeakingText = null;
      _soundwaveController.stop();
    });
  }

  void _startListening(String questionText) {
    _transcriptionTimer?.cancel();
    
    String targetAnswer = "I believe that in modern mobile engineering, we should focus on separation of concerns. "
        "Business logic should be handled separate from widgets using safe architectures like Riverpod. "
        "This facilitates writing modular unit tests, improves code clarity, and streamlines build integration.";
    
    if (questionText.toLowerCase().contains('journey') || questionText.toLowerCase().contains('yourself')) {
      targetAnswer = "I am a dedicated computer applications graduate and developer. "
          "My primary focus is on mobile platform architectures, specifically crafting fluid user experiences "
          "using Dart and Flutter. I aim to write testable, clean code that integrates with backend layers seamlessly.";
    } else if (questionText.toLowerCase().contains('conflict') || questionText.toLowerCase().contains(' STAR ')) {
      targetAnswer = "In a recent project, we faced a major caching sync bottleneck. "
          "I set up structured local state caches using Shared Preferences, isolating the synchronization logic. "
          "This resolved the race conditions and reduced network payloads by thirty percent.";
    }

    _currentOptimalTokens = targetAnswer.split(' ');
    _transcriptionWordIndex = 0;
    _listeningTranscript = '';
    
    setState(() {
      _isListening = true;
    });
    
    _soundwaveController.repeat(reverse: true);
    
    _transcriptionTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (_transcriptionWordIndex < _currentOptimalTokens.length) {
        setState(() {
          _listeningTranscript += '${_currentOptimalTokens[_transcriptionWordIndex]} ';
          _transcriptionWordIndex++;
        });
      } else {
        timer.cancel();
        setState(() {
          _soundwaveController.stop();
        });
      }
    });
  }

  void _stopListening(bool submit) {
    _transcriptionTimer?.cancel();
    _soundwaveController.stop();
    setState(() {
      _isListening = false;
    });
    
    if (submit && _listeningTranscript.trim().isNotEmpty) {
      ref.read(interviewProvider.notifier).submitAnswer(_listeningTranscript.trim());
      _answerController.clear();
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _soundwaveController.dispose();
    _transcriptionTimer?.cancel();
    _companyController.dispose();
    _answerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interviewProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Mock Interview'),
        actions: [
          if (state.status != InterviewStatus.setup)
            IconButton(
              icon: const Icon(Icons.exit_to_app),
              onPressed: () {
                _showExitWarningDialog();
              },
              tooltip: 'Exit Mock Interview',
            ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildBody(state, theme, isDark),
            ),
            if (_isListening)
              _buildListeningOverlay(theme, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(InterviewState state, ThemeData theme, bool isDark) {
    switch (state.status) {
      case InterviewStatus.setup:
        return _buildSetupView(theme, isDark);
      case InterviewStatus.active:
        _scrollToBottom();
        return _buildChatView(theme, isDark, state);
      case InterviewStatus.grading:
        return _buildGradingView(theme, isDark, state.gradingPhase);
      case InterviewStatus.feedback:
        return _buildFeedbackView(theme, isDark, state);
    }
  }

  // --- 1. Setup Form Screen ---
  Widget _buildSetupView(ThemeData theme, bool isDark) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo header
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Configure Mock Interview',
                textAlign: TextAlign.center,
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Practice HR or core technical questions generated specifically for your selected role.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 32),

              // Setup Card Form
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Job Role Selection
                    Text(
                      'Target Job Role',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      items: _roles.map((role) {
                        return DropdownMenuItem(value: role, child: Text(role));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedRole = val);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Category Selection
                    Text(
                      'Interview Category',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: _categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: ChoiceChip(
                              label: Center(
                                child: Text(
                                  cat,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.primary,
                              onSelected: (selected) {
                                if (selected) setState(() => _selectedCategory = cat);
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Difficulty Selection
                    Text(
                      'Difficulty Level',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: _difficulties.map((diff) {
                        final isSelected = _selectedDifficulty == diff;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.0),
                            child: ChoiceChip(
                              label: Center(
                                child: Text(
                                  diff,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.primary,
                              onSelected: (selected) {
                                if (selected) setState(() => _selectedDifficulty = diff);
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Optional Company Input
                    Text(
                      'Target Company (Optional)',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _companyController,
                      decoration: const InputDecoration(
                        labelText: 'e.g., Google, Meta, Startup',
                        prefixIcon: Icon(Icons.business_outlined),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Start button
              GradientButton(
                text: 'Start Mock Interview',
                onPressed: () {
                  ref.read(interviewProvider.notifier).startInterview(
                        role: _selectedRole,
                        difficulty: _selectedDifficulty,
                        category: _selectedCategory,
                        company: _companyController.text.trim(),
                      );
                },
                icon: Icons.play_arrow_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. Conversational Chat Screen ---
  Widget _buildChatView(ThemeData theme, bool isDark, InterviewState state) {
    final progressVal = state.questions.isEmpty
        ? 0.0
        : (state.currentQuestionIndex) / state.questions.length;
        

    return Column(
      children: [
        // Progress bar header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${state.currentQuestionIndex + 1} of ${state.questions.length}',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progressVal,
                        minHeight: 6,
                        color: AppColors.primary,
                        backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  state.difficulty,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(
                  _isVoiceMode ? Icons.mic : Icons.mic_none,
                  color: _isVoiceMode ? AppColors.primary : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _isVoiceMode = !_isVoiceMode;
                    if (!_isVoiceMode) {
                      _stopSpeaking();
                      _stopListening(false);
                    }
                  });
                },
                tooltip: 'Toggle Voice Assistant Mode',
              ),
            ],
          ),
        ),

        // Conversational list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            itemCount: (state.currentQuestionIndex * 2) + 1,
            itemBuilder: (context, index) {
              final isInterviewer = index % 2 == 0;
              final questionIndex = index ~/ 2;

              if (isInterviewer) {
                // AI Question Bubble
                final questionText = state.questions[questionIndex].text;
                return _buildAiBubble(theme, isDark, questionText);
              } else {
                // User Answer Bubble
                final answerText = state.userAnswers[questionIndex];
                return _buildUserBubble(theme, isDark, answerText);
              }
            },
          ),
        ),

        // Text input bar or voice input panel
        _isVoiceMode
            ? _buildVoiceInputBar(theme, isDark, state)
            : _buildTextInputBar(theme, isDark, state),
      ],
    );
  }

  Widget _buildAiBubble(ThemeData theme, bool isDark, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_currentlySpeakingText == text) ...[
                          _buildSoundwaveVisualizer(isDark),
                          const SizedBox(width: 8),
                        ],
                        IconButton(
                          icon: Icon(
                            _currentlySpeakingText == text ? Icons.volume_up : Icons.volume_mute,
                            color: _currentlySpeakingText == text ? AppColors.primary : Colors.grey,
                            size: 18,
                          ),
                          onPressed: () => _speak(text),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          tooltip: 'Read Aloud',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 32), // push space to right
        ],
      ),
    );
  }

  Widget _buildUserBubble(ThemeData theme, bool isDark, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 32), // push space to left
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                ),
              ),
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, size: 16),
          ),
        ],
      ),
    );
  }

  // --- 3. Grading Progress View ---
  Widget _buildGradingView(ThemeData theme, bool isDark, String phaseText) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                strokeWidth: 6,
                color: AppColors.primary,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
              ),
            ),
            const SizedBox(height: 36),
            Text(
              'Generating Performance Scorecard...',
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
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 4. Performance Feedback Dashboard View ---
  Widget _buildFeedbackView(ThemeData theme, bool isDark, InterviewState state) {
    final feedback = state.feedback;
    if (feedback == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner congrats header
          Row(
            children: [
              const Icon(Icons.military_tech_outlined, color: AppColors.success, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interview Feedback Compiled',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Completed ${state.category} session',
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

          // Double circular gauge card
          _buildScoresDashboard(theme, isDark, feedback),
          const SizedBox(height: 24),

          // Overview text summary
          Text(
            'Overall Evaluation Summary',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GlassCard(
            child: Text(
              feedback.summary,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
          const SizedBox(height: 24),

          // Expandable Q&A Feedback tile logs
          Text(
            'Question-by-Question Grading',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildQuestionsFeedbackList(theme, isDark, feedback.questionFeedbacks),
          const SizedBox(height: 32),

          // Re-attempt button
          GradientButton(
            text: 'Configure New Session',
            onPressed: () => ref.read(interviewProvider.notifier).reset(),
            icon: Icons.refresh,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildScoresDashboard(ThemeData theme, bool isDark, SessionFeedback fb) {
    return GlassCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildGaugeItem(theme, isDark, 'Technical', fb.technicalScore, AppColors.primary),
              _buildGaugeItem(theme, isDark, 'Communication', fb.communicationScore, AppColors.secondary),
            ],
          ),
          const Divider(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Combined Performance Rating',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${fb.overallScore}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: fb.overallScore / 100,
              minHeight: 8,
              color: AppColors.success,
              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGaugeItem(ThemeData theme, bool isDark, String label, int value, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                value: value / 100,
                strokeWidth: 8,
                color: color,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
              ),
            ),
            Text(
              '$value%',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsFeedbackList(ThemeData theme, bool isDark, List<QuestionFeedback> list) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          separatorBuilder: (context, index) => Divider(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            height: 1,
          ),
          itemBuilder: (context, index) {
            final fb = list[index];
            Color ratingColor = AppColors.success;
            if (fb.score < 8) ratingColor = AppColors.warning;
            if (fb.score < 5) ratingColor = AppColors.error;

            return ExpansionTile(
              leading: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: ratingColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: ratingColor.withOpacity(0.3)),
                ),
                child: Text(
                  '${fb.score}/10',
                  style: TextStyle(
                    color: ratingColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              title: Text(
                fb.questionText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Builder(
                builder: (context) {
                  final isSaved = ref.watch(bookmarkProvider).any((item) => item.content == fb.questionText && item.type == 'question');
                  return IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
                      color: isSaved ? AppColors.primary : Colors.grey,
                    ),
                    onPressed: () {
                      if (isSaved) {
                        ref.read(bookmarkProvider.notifier).removeBookmarkByContent(fb.questionText, 'question');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Question removed from saved.'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      } else {
                        ref.read(bookmarkProvider.notifier).addBookmark(
                          type: 'question',
                          title: 'Interview Q: ${fb.questionText.substring(0, fb.questionText.length > 25 ? 25 : fb.questionText.length)}...',
                          content: fb.questionText,
                          supplementary: fb.idealAnswer,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Question saved to bookmarks!'),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // User Answer Log
                      _buildFeedbackSegment(
                        theme,
                        'Your Response:',
                        fb.userAnswer,
                        isDark ? Colors.grey[900]! : Colors.grey[100]!,
                        isDark ? Colors.red[300]! : Colors.red[800]!,
                      ),
                      const SizedBox(height: 12),
                      // Ideal Guideline Log
                      _buildFeedbackSegment(
                        theme,
                        'Ideal Guideline:',
                        fb.idealAnswer,
                        isDark ? Colors.indigo[950]!.withOpacity(0.3) : Colors.indigo[50]!,
                        AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      // AI Correction Details
                      _buildFeedbackSegment(
                        theme,
                        'AI Recommendation Details:',
                        fb.comments,
                        isDark ? Colors.teal[950]!.withOpacity(0.2) : Colors.teal[50]!,
                        AppColors.success,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFeedbackSegment(ThemeData theme, String header, String body, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            header,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textColor,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.4,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // --- Exit dialogs warning warning ---
  void _showExitWarningDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Exit Session?'),
          content: const Text('Are you sure you want to stop this mock interview? Your active progress will not be graded.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(interviewProvider.notifier).reset();
              },
              child: const Text(
                'Exit Session',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextInputBar(ThemeData theme, bool isDark, InterviewState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextFormField(
              controller: _answerController,
              maxLines: 4,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: 'Type your answer here...',
                fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 48,
            width: 48,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: () {
                final text = _answerController.text.trim();
                if (text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please type an answer to continue!')),
                  );
                  return;
                }
                ref.read(interviewProvider.notifier).submitAnswer(text);
                _answerController.clear();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceInputBar(ThemeData theme, bool isDark, InterviewState state) {
    final activeQuestion = state.questions[state.currentQuestionIndex].text;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Column(
        children: [
          Text(
            'TAP MIC TO DICTATE RESPONSE',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _startListening(activeQuestion),
            child: Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.mic, color: Colors.white, size: 36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListeningOverlay(ThemeData theme, bool isDark) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.6),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Voice Assistant Active',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _stopListening(false),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Pulse Wave visualizer
                Center(child: _buildSoundwaveVisualizer(isDark)),
                const SizedBox(height: 24),
                // Running transcript box
                Container(
                  height: 120,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[900] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _listeningTranscript.isEmpty ? 'Listening...' : _listeningTranscript,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: _listeningTranscript.isEmpty ? FontStyle.italic : FontStyle.normal,
                        color: _listeningTranscript.isEmpty ? Colors.grey : null,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _stopListening(false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GradientButton(
                        onPressed: () => _stopListening(true),
                        text: 'Send Answer',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSoundwaveVisualizer(bool isDark) {
    return AnimatedBuilder(
      animation: _soundwaveController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(7, (index) {
            final val = (index - 3).abs();
            final heightFactor = 0.3 + (0.7 * _soundwaveController.value);
            final scale = (1.0 - (val * 0.15)) * heightFactor;
            final barHeight = 16.0 + (32.0 * scale);

            return Container(
              width: 6,
              height: barHeight,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.5 + (0.5 * scale)),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        );
      },
    );
  }
}

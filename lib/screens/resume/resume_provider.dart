import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../profile/profile_provider.dart';

enum ResumeStatus { idle, picking, parsing, success, error }

class GrammarSuggestion {
  final String original;
  final String replacement;
  final String reason;

  GrammarSuggestion({
    required this.original,
    required this.replacement,
    required this.reason,
  });
}

class KeywordAnalysis {
  final String keyword;
  final int count;
  final String status; // 'Found', 'Missing', 'Low'

  KeywordAnalysis({
    required this.keyword,
    required this.count,
    required this.status,
  });
}

class ResumeState {
  final ResumeStatus status;
  final String? fileName;
  final int atsScore;
  final int qualityScore;
  final List<String> missingSkills;
  final List<GrammarSuggestion> grammarSuggestions;
  final List<KeywordAnalysis> keywordAnalysis;
  final List<String> improvementTips;
  final String? errorMessage;
  final String parsingPhase;

  ResumeState({
    required this.status,
    this.fileName,
    this.atsScore = 0,
    this.qualityScore = 0,
    this.missingSkills = const [],
    this.grammarSuggestions = const [],
    this.keywordAnalysis = const [],
    this.improvementTips = const [],
    this.errorMessage,
    this.parsingPhase = '',
  });

  ResumeState copyWith({
    ResumeStatus? status,
    String? fileName,
    int? atsScore,
    int? qualityScore,
    List<String>? missingSkills,
    List<GrammarSuggestion>? grammarSuggestions,
    List<KeywordAnalysis>? keywordAnalysis,
    List<String>? improvementTips,
    String? errorMessage,
    String? parsingPhase,
  }) {
    return ResumeState(
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
      atsScore: atsScore ?? this.atsScore,
      qualityScore: qualityScore ?? this.qualityScore,
      missingSkills: missingSkills ?? this.missingSkills,
      grammarSuggestions: grammarSuggestions ?? this.grammarSuggestions,
      keywordAnalysis: keywordAnalysis ?? this.keywordAnalysis,
      improvementTips: improvementTips ?? this.improvementTips,
      errorMessage: errorMessage ?? this.errorMessage,
      parsingPhase: parsingPhase ?? this.parsingPhase,
    );
  }
}

class ResumeNotifier extends StateNotifier<ResumeState> {
  final Ref ref;
  ResumeNotifier(this.ref) : super(ResumeState(status: ResumeStatus.idle));

  Future<void> pickAndAnalyzeResume() async {
    try {
      state = state.copyWith(status: ResumeStatus.picking, errorMessage: null);

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null || result.files.isEmpty) {
        state = state.copyWith(status: state.fileName != null ? ResumeStatus.success : ResumeStatus.idle);
        return;
      }

      final pickedFile = result.files.first;
      state = state.copyWith(
        status: ResumeStatus.parsing,
        fileName: pickedFile.name,
        parsingPhase: 'Extracting PDF content structure...',
      );

      // Phase 1 loader delay
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      state = state.copyWith(parsingPhase: 'Analyzing syntax, style & grammar...');

      // Phase 2 loader delay
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      state = state.copyWith(parsingPhase: 'Calculating keyword density & ATS matches...');

      // Phase 3 loader delay
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;

      // Generate mock analysis report
      final reports = _getMockReports(pickedFile.name);
      
      state = state.copyWith(
        status: ResumeStatus.success,
        atsScore: reports.atsScore,
        qualityScore: reports.qualityScore,
        missingSkills: reports.missingSkills,
        grammarSuggestions: reports.grammarSuggestions,
        keywordAnalysis: reports.keywordAnalysis,
        improvementTips: reports.improvementTips,
      );

      // Save log to profile history
      ref.read(profileProvider.notifier).addResumeLog(pickedFile.name, reports.atsScore);
    } catch (e) {
      state = state.copyWith(
        status: ResumeStatus.error,
        errorMessage: 'Failed to process file: ${e.toString()}',
      );
    }
  }

  void reset() {
    state = ResumeState(status: ResumeStatus.idle);
  }

  _MockReport _getMockReports(String filename) {
    final lowerName = filename.toLowerCase();
    
    // Customize mock report based on name clues to simulate real intelligence!
    if (lowerName.contains('flutter') || lowerName.contains('dart') || lowerName.contains('mobile')) {
      return _MockReport(
        atsScore: 84,
        qualityScore: 88,
        missingSkills: ['BLoC', 'CI/CD Pipelines', 'Platform Channels', 'Unit Testing'],
        grammarSuggestions: [
          GrammarSuggestion(
            original: 'Responsible for developing flutter application.',
            replacement: 'Developed and optimized high-performance Flutter applications.',
            reason: 'Use strong action verbs and remove weak descriptors like "responsible for".',
          ),
          GrammarSuggestion(
            original: 'Help in debugging issues.',
            replacement: 'Resolved critical integration bottlenecks.',
            reason: 'Stronger professional wording improves perceived technical capability.',
          ),
        ],
        keywordAnalysis: [
          KeywordAnalysis(keyword: 'Flutter', count: 8, status: 'Found'),
          KeywordAnalysis(keyword: 'Dart', count: 5, status: 'Found'),
          KeywordAnalysis(keyword: 'Riverpod', count: 3, status: 'Found'),
          KeywordAnalysis(keyword: 'Firebase', count: 4, status: 'Found'),
          KeywordAnalysis(keyword: 'State Management', count: 1, status: 'Low'),
          KeywordAnalysis(keyword: 'BLoC', count: 0, status: 'Missing'),
        ],
        improvementTips: [
          'Add quantitative metrics to your projects, e.g., "Improved app rendering speeds by 25%".',
          'Include cloud integrations or CI/CD pipelines (e.g., Codemagic, GitHub Actions) to stand out.',
          'Differentiate your Flutter state management projects, showing familiarity with both Riverpod and BLoC.',
        ],
      );
    } else if (lowerName.contains('web') || lowerName.contains('react') || lowerName.contains('js') || lowerName.contains('frontend')) {
      return _MockReport(
        atsScore: 76,
        qualityScore: 80,
        missingSkills: ['TypeScript', 'Next.js', 'Webpack', 'TailwindCSS', 'SEO Optimization'],
        grammarSuggestions: [
          GrammarSuggestion(
            original: 'I made the site load faster.',
            replacement: 'Optimized asset delivery and reduced bundle size, improving load speeds by 40%.',
            reason: 'Be specific and quantitative. "Made" is too passive.',
          ),
        ],
        keywordAnalysis: [
          KeywordAnalysis(keyword: 'React', count: 6, status: 'Found'),
          KeywordAnalysis(keyword: 'JavaScript', count: 7, status: 'Found'),
          KeywordAnalysis(keyword: 'CSS', count: 4, status: 'Found'),
          KeywordAnalysis(keyword: 'HTML', count: 3, status: 'Found'),
          KeywordAnalysis(keyword: 'TypeScript', count: 0, status: 'Missing'),
          KeywordAnalysis(keyword: 'Next.js', count: 0, status: 'Missing'),
        ],
        improvementTips: [
          'Detail your experience with modern React patterns (e.g., hooks, context, server components).',
          'Highlight web vitals improvement projects specifically (CLS, LCP, FID).',
          'Move away from basic HTML/CSS descriptors towards build pipelines and modern styling frameworks.',
        ],
      );
    } else {
      // Default generic developer report
      return _MockReport(
        atsScore: 68,
        qualityScore: 72,
        missingSkills: ['System Design', 'Docker/Containers', 'RESTful API Optimization', 'Agile Methodologies'],
        grammarSuggestions: [
          GrammarSuggestion(
            original: 'Worked on database queries.',
            replacement: 'Designed database indexing structures, reducing latency by 15%.',
            reason: 'Replace passive phrases like "worked on" with exact technical actions.',
          ),
          GrammarSuggestion(
            original: 'Participated in meetings.',
            replacement: 'Collaborated in agile sprint cycles to align development targets.',
            reason: 'Frame standard meetings as teamwork contributions.',
          ),
        ],
        keywordAnalysis: [
          KeywordAnalysis(keyword: 'Database', count: 3, status: 'Found'),
          KeywordAnalysis(keyword: 'Java/Python', count: 2, status: 'Found'),
          KeywordAnalysis(keyword: 'APIs', count: 1, status: 'Low'),
          KeywordAnalysis(keyword: 'Docker', count: 0, status: 'Missing'),
          KeywordAnalysis(keyword: 'System Design', count: 0, status: 'Missing'),
        ],
        improvementTips: [
          'Format your resume as a single-column document to prevent parsing errors on standard ATS tools.',
          'Adopt the STAR methodology (Situation, Task, Action, Result) for writing your project items.',
          'Emphasize automated testing coverage or DevOps cloud deployment processes.',
        ],
      );
    }
  }
}

class _MockReport {
  final int atsScore;
  final int qualityScore;
  final List<String> missingSkills;
  final List<GrammarSuggestion> grammarSuggestions;
  final List<KeywordAnalysis> keywordAnalysis;
  final List<String> improvementTips;

  _MockReport({
    required this.atsScore,
    required this.qualityScore,
    required this.missingSkills,
    required this.grammarSuggestions,
    required this.keywordAnalysis,
    required this.improvementTips,
  });
}

final resumeProvider = StateNotifierProvider<ResumeNotifier, ResumeState>((ref) {
  return ResumeNotifier(ref);
});

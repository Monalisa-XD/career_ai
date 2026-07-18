import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../profile/profile_provider.dart';

enum InterviewStatus { setup, active, grading, feedback }

class MockQuestion {
  final String id;
  final String text;
  final String idealAnswer;
  final String category; // 'Technical', 'HR'

  MockQuestion({
    required this.id,
    required this.text,
    required this.idealAnswer,
    required this.category,
  });
}

class QuestionFeedback {
  final String questionText;
  final String idealAnswer;
  final String userAnswer;
  final int score; // 1 to 10
  final String comments;

  QuestionFeedback({
    required this.questionText,
    required this.idealAnswer,
    required this.userAnswer,
    required this.score,
    required this.comments,
  });
}

class SessionFeedback {
  final int communicationScore; // 0 to 100
  final int technicalScore; // 0 to 100
  final int overallScore; // 0 to 100
  final String summary;
  final List<QuestionFeedback> questionFeedbacks;

  SessionFeedback({
    required this.communicationScore,
    required this.technicalScore,
    required this.overallScore,
    required this.summary,
    required this.questionFeedbacks,
  });
}

class InterviewState {
  final InterviewStatus status;
  final String role;
  final String difficulty;
  final String category;
  final String company;
  final List<MockQuestion> questions;
  final int currentQuestionIndex;
  final List<String> userAnswers;
  final SessionFeedback? feedback;
  final String gradingPhase;

  InterviewState({
    required this.status,
    this.role = 'Flutter Developer',
    this.difficulty = 'Intermediate',
    this.category = 'Technical',
    this.company = '',
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.userAnswers = const [],
    this.feedback,
    this.gradingPhase = '',
  });

  InterviewState copyWith({
    InterviewStatus? status,
    String? role,
    String? difficulty,
    String? category,
    String? company,
    List<MockQuestion>? questions,
    int? currentQuestionIndex,
    List<String>? userAnswers,
    SessionFeedback? feedback,
    String? gradingPhase,
  }) {
    return InterviewState(
      status: status ?? this.status,
      role: role ?? this.role,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      company: company ?? this.company,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      userAnswers: userAnswers ?? this.userAnswers,
      feedback: feedback ?? this.feedback,
      gradingPhase: gradingPhase ?? this.gradingPhase,
    );
  }
}

class InterviewNotifier extends StateNotifier<InterviewState> {
  final Ref ref;
  InterviewNotifier(this.ref) : super(InterviewState(status: InterviewStatus.setup));

  void startInterview({
    required String role,
    required String difficulty,
    required String category,
    required String company,
  }) {
    final questions = _generateQuestions(role, difficulty, category, company);
    state = InterviewState(
      status: InterviewStatus.active,
      role: role,
      difficulty: difficulty,
      category: category,
      company: company,
      questions: questions,
      currentQuestionIndex: 0,
      userAnswers: [],
    );
  }

  Future<void> submitAnswer(String answer) async {
    final updatedAnswers = [...state.userAnswers, answer];
    
    if (state.currentQuestionIndex < state.questions.length - 1) {
      state = state.copyWith(
        userAnswers: updatedAnswers,
        currentQuestionIndex: state.currentQuestionIndex + 1,
      );
    } else {
      // Completed all questions, move to grading simulation
      state = state.copyWith(
        userAnswers: updatedAnswers,
        status: InterviewStatus.grading,
        gradingPhase: 'Analyzing semantic alignment of answers...',
      );

      // Phase 1 loader delay
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      state = state.copyWith(gradingPhase: 'Evaluating vocabulary & communication clarity...');

      // Phase 2 loader delay
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      state = state.copyWith(gradingPhase: 'Compiling structural suggestions & action tips...');

      // Phase 3 loader delay
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;

      // Calculate final feedback scores
      final finalFeedback = _generateFeedback(state.role, state.difficulty, state.questions, updatedAnswers);

      state = state.copyWith(
        status: InterviewStatus.feedback,
        feedback: finalFeedback,
      );

      // Save log to profile history
      ref.read(profileProvider.notifier).addInterviewLog(
            role: state.role,
            category: state.category,
            difficulty: state.difficulty,
            score: finalFeedback.overallScore,
          );
    }
  }

  void reset() {
    state = InterviewState(status: InterviewStatus.setup);
  }

  List<MockQuestion> _generateQuestions(String role, String difficulty, String category, String company) {
    final isHR = category == 'HR';
    final targetCompany = company.isEmpty ? 'top tech companies' : company;

    if (isHR) {
      return [
        MockQuestion(
          id: 'hr_1',
          category: 'HR',
          text: 'Tell me about yourself and your journey as a developer.',
          idealAnswer: 'Highlight your education, core programming skills, key projects, and career motivation in a structured chronological format (e.g. past, present, future).',
        ),
        MockQuestion(
          id: 'hr_2',
          category: 'HR',
          text: 'Describe a challenging project conflict or bug you resolved. How did you handle it?',
          idealAnswer: 'Use the STAR method: explain the Situation, the Task at hand, the Actions you personally took to resolve it, and the quantitative Result/lessons learned.',
        ),
        MockQuestion(
          id: 'hr_3',
          category: 'HR',
          text: 'Why do you want to join $targetCompany, and where do you see yourself in 3 years?',
          idealAnswer: 'Align your goals with the company mission, show interest in their specific products, and express a desire to grow technically into leadership or architecture roles.',
        ),
      ];
    }

    // Role specific technical questions
    if (role.toLowerCase().contains('flutter') || role.toLowerCase().contains('dart')) {
      if (difficulty == 'Beginner') {
        return [
          MockQuestion(
            id: 'fl_beg_1',
            category: 'Technical',
            text: 'What is the difference between a StatelessWidget and a StatefulWidget in Flutter?',
            idealAnswer: 'StatelessWidget is immutable, meaning its properties cannot change and it builds once. StatefulWidget holds mutable State objects which trigger rebuilds via setState().',
          ),
          MockQuestion(
            id: 'fl_beg_2',
            category: 'Technical',
            text: 'Explain the role of pubspec.yaml file in a Flutter project.',
            idealAnswer: 'It acts as the project configuration file, declaring assets, custom fonts, environment SDK versions, and managing pub.dev dependencies.',
          ),
          MockQuestion(
            id: 'fl_beg_3',
            category: 'Technical',
            text: 'What is a BuildContext, and why is it important?',
            idealAnswer: 'BuildContext is a handle to the location of a widget in the widget tree, used by elements to locate ancestors like Themes, MediaQueries, or Navigators.',
          ),
        ];
      } else if (difficulty == 'Intermediate') {
        return [
          MockQuestion(
            id: 'fl_int_1',
            category: 'Technical',
            text: 'How do you handle asynchronous operations in Dart? Explain Future, async, and await.',
            idealAnswer: 'Futures represent delayed computations. Declaring a function async allows using the await keyword to suspend execution until a Future completes, preventing main thread blocks.',
          ),
          MockQuestion(
            id: 'fl_int_2',
            category: 'Technical',
            text: 'What are the main state management approaches in Flutter, and which one do you prefer and why?',
            idealAnswer: 'Key approaches include Riverpod, BLoC, Provider, and Redux. Riverpod is preferred for compile-time safety, freedom from BuildContext, and ease of dependency testing.',
          ),
          MockQuestion(
            id: 'fl_int_3',
            category: 'Technical',
            text: 'What is the difference between hot reload and hot restart in Flutter development?',
            idealAnswer: 'Hot reload compiles modified source code and injects it into the VM, maintaining state. Hot restart re-compiles the code, clears the state, and restarts the app.',
          ),
        ];
      } else {
        // Advanced
        return [
          MockQuestion(
            id: 'fl_adv_1',
            category: 'Technical',
            text: 'Explain how Flutter renders widgets. Detail the roles of Widget, Element, and RenderObject.',
            idealAnswer: 'Flutter uses three trees: Widget tree (declarative blueprints), Element tree (lifecycle and structural bindings matching widgets to render nodes), and RenderObject tree (handles layout and painting).',
          ),
          MockQuestion(
            id: 'fl_adv_2',
            category: 'Technical',
            text: 'How do Dart Streams work? Differentiate between single-subscription streams and broadcast streams.',
            idealAnswer: 'Streams deliver sequential asynchronous events. Single-subscription streams permit only one active listener and buffer data, while broadcast streams allow multiple subscribers simultaneously.',
          ),
          MockQuestion(
            id: 'fl_adv_3',
            category: 'Technical',
            text: 'What are Platform Channels, and how do you implement them to call native iOS/Android code?',
            idealAnswer: 'Platform Channels route messages between Dart code and native hosts (Java/Kotlin, ObjC/Swift) using binary codecs. MethodChannel handles single invocations, EventChannel handles streams.',
          ),
        ];
      }
    } else if (role.toLowerCase().contains('react') || role.toLowerCase().contains('js') || role.toLowerCase().contains('web')) {
      return [
        MockQuestion(
          id: 'web_1',
          category: 'Technical',
          text: 'What is the Virtual DOM, and how does React use diffing algorithms to update the UI?',
          idealAnswer: 'The Virtual DOM is an in-memory representation of real elements. When state changes, React builds a new virtual tree, diffs it with the previous, and batches minimal DOM updates (Reconciliation).',
        ),
        MockQuestion(
          id: 'web_2',
          category: 'Technical',
          text: 'Explain the difference between Server-Side Rendering (SSR) and Client-Side Rendering (CSR).',
          idealAnswer: 'CSR loads a blank HTML shell and populates it via JavaScript in the browser. SSR compiles full HTML on the server per request, improving SEO and initial page paint speeds.',
        ),
        MockQuestion(
          id: 'web_3',
          category: 'Technical',
          text: 'What are React Hooks? Explain the rules of Hooks and hook dependencies.',
          idealAnswer: 'Hooks let functional components tap into state/lifecycle. Rules: only call them at top level (not in loops or conditionals) and only in React functions. Dependencies control when hook effects run.',
        ),
      ];
    } else {
      // Default Generic Software Engineer
      return [
        MockQuestion(
          id: 'eng_1',
          category: 'Technical',
          text: 'What is the difference between SQL and NoSQL databases, and when would you choose one over the other?',
          idealAnswer: 'SQL databases are relational, schema-enforced, and scale vertically (ideal for transactions). NoSQL databases are non-relational, flexible-schema, and scale horizontally (ideal for high-throughput).',
        ),
        MockQuestion(
          id: 'eng_2',
          category: 'Technical',
          text: 'Explain the concepts of REST APIs and how they differ from GraphQL endpoints.',
          idealAnswer: 'REST uses standardized HTTP verbs and resources at distinct URLs, often leading to over/under-fetching. GraphQL exposes a single endpoint allowing clients to query exactly the fields they need.',
        ),
        MockQuestion(
          id: 'eng_3',
          category: 'Technical',
          text: 'What are the SOLID principles of Object-Oriented Design?',
          idealAnswer: 'Single Responsibility, Open/Closed (extend, don\'t modify), Liskov Substitution, Interface Segregation (keep interfaces focused), and Dependency Inversion (depend on abstractions).',
        ),
      ];
    }
  }

  SessionFeedback _generateFeedback(String role, String difficulty, List<MockQuestion> questions, List<String> answers) {
    final List<QuestionFeedback> questionFeedbacks = [];
    int totalScore = 0;

    for (int i = 0; i < questions.length; i++) {
      final question = questions[i];
      final answer = i < answers.length ? answers[i].trim() : '';

      // Simple metric calculation
      final wordCount = answer.split(RegExp(r'\s+')).length;
      int score = 5; // Baseline
      String comments = '';

      if (answer.isEmpty) {
        score = 1;
        comments = 'No answer was provided. Make sure to attempt every question, even if only defining foundational terms.';
      } else if (wordCount < 8) {
        score = 4;
        comments = 'Answer is too brief. Elaborate on core concepts, provide specific architectural details, or explain code implementation steps.';
      } else {
        // High quality answer check simulation
        score = 8;
        comments = 'Excellent structure. You successfully highlighted key terminology. To make it a perfect 10, include a brief project example where you applied this pattern.';
      }

      totalScore += score;
      questionFeedbacks.add(
        QuestionFeedback(
          questionText: question.text,
          idealAnswer: question.idealAnswer,
          userAnswer: answer.isEmpty ? '[No response typed]' : answer,
          score: score,
          comments: comments,
        ),
      );
    }

    final avgQuestionScore = (totalScore / questions.length) * 10; // scale to 100
    final techScore = avgQuestionScore.round();
    final commScore = answers.any((a) => a.split(RegExp(r'\s+')).length > 25) ? 88 : 74;
    final overall = ((techScore + commScore) / 2).round();

    return SessionFeedback(
      communicationScore: commScore,
      technicalScore: techScore,
      overallScore: overall,
      summary: 'You demonstrated solid foundational knowledge for a $difficulty level $role interview. Your code flow descriptions were clear. Focus on adding quantitative project results and sizing native bindings for advanced concepts.',
      questionFeedbacks: questionFeedbacks,
    );
  }
}

final interviewProvider = StateNotifierProvider<InterviewNotifier, InterviewState>((ref) {
  return InterviewNotifier(ref);
});

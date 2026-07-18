import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Milestone {
  final String id;
  final String title;
  final String description;
  final List<String> skills;
  final bool isCompleted;
  final String studyTip;

  Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.skills,
    this.isCompleted = false,
    required this.studyTip,
  });

  Milestone copyWith({bool? isCompleted}) {
    return Milestone(
      id: id,
      title: title,
      description: description,
      skills: skills,
      isCompleted: isCompleted ?? this.isCompleted,
      studyTip: studyTip,
    );
  }
}

class Roadmap {
  final String id;
  final String title;
  final String description;
  final String icon; // Icon name reference
  final List<Milestone> milestones;

  Roadmap({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.milestones,
  });

  double get progress {
    if (milestones.isEmpty) return 0.0;
    final completed = milestones.where((m) => m.isCompleted).length;
    return completed / milestones.length;
  }

  Roadmap copyWith({List<Milestone>? milestones}) {
    return Roadmap(
      id: id,
      title: title,
      description: description,
      icon: icon,
      milestones: milestones ?? this.milestones,
    );
  }
}

class RoadmapNotifier extends StateNotifier<List<Roadmap>> {
  RoadmapNotifier() : super([]) {
    _initializeRoadmaps();
  }

  static const String _prefsKey = 'completed_milestones';
  SharedPreferences? _prefs;

  Future<void> _initializeRoadmaps() async {
    // 1. Setup base static roadmaps list
    final baseRoadmaps = _getRawRoadmaps();

    try {
      // 2. Load SharedPreferences completed keys
      _prefs = await SharedPreferences.getInstance();
      final completedIds = _prefs?.getStringList(_prefsKey) ?? [];

      if (completedIds.isNotEmpty) {
        // 3. Map completed flags onto static objects
        final loadedRoadmaps = baseRoadmaps.map((roadmap) {
          final updatedMilestones = roadmap.milestones.map((m) {
            if (completedIds.contains(m.id)) {
              return m.copyWith(isCompleted: true);
            }
            return m;
          }).toList();
          return roadmap.copyWith(milestones: updatedMilestones);
        }).toList();
        state = loadedRoadmaps;
      } else {
        state = baseRoadmaps;
      }
    } catch (e) {
      // Fallback if shared preferences is unavailable
      state = baseRoadmaps;
    }
  }

  Future<void> toggleMilestone(String roadmapId, String milestoneId) async {
    state = state.map((roadmap) {
      if (roadmap.id == roadmapId) {
        final updatedMilestones = roadmap.milestones.map((m) {
          if (m.id == milestoneId) {
            return m.copyWith(isCompleted: !m.isCompleted);
          }
          return m;
        }).toList();
        return roadmap.copyWith(milestones: updatedMilestones);
      }
      return roadmap;
    }).toList();

    // Persist completed IDs to cache
    if (_prefs != null) {
      final List<String> completedIds = [];
      for (final r in state) {
        for (final m in r.milestones) {
          if (m.isCompleted) {
            completedIds.add(m.id);
          }
        }
      }
      await _prefs!.setStringList(_prefsKey, completedIds);
    }
  }

  List<Roadmap> _getRawRoadmaps() {
    return [
      Roadmap(
        id: 'flutter',
        title: 'Flutter Developer',
        description: 'Build native high-performance mobile, web, and desktop apps with a single codebase.',
        icon: 'phone_android',
        milestones: [
          Milestone(
            id: 'fl_m1',
            title: 'Dart Fundamentals',
            description: 'Master core Dart programming, object-oriented concepts, and basic types.',
            skills: ['Variables & Types', 'Functions & Lexical Scope', 'OOP Inheritances', 'Asynchronous Futures'],
            studyTip: 'Practicing Dart asynchronous streams early helps in scaling large state architectures.',
          ),
          Milestone(
            id: 'fl_m2',
            title: 'UI & Layout System',
            description: 'Learn stateless/stateful widget construction, rendering frameworks, and flex alignments.',
            skills: ['Row & Column Alignment', 'ListView & GridView Builders', 'Material Design Themes', 'Custom Painters'],
            studyTip: 'Avoid nesting too many Columns. Use LayoutBuilder to construct responsive screens.',
          ),
          Milestone(
            id: 'fl_m3',
            title: 'State Management & DI',
            description: 'Manage active variables, providers, notifications, and modular dependencies.',
            skills: ['Riverpod state provider', 'StateNotifier & AsyncNotifier', 'ChangeNotifier fallback', 'Dependency Injection'],
            studyTip: 'Prefer Riverpod AsyncNotifier for asynchronous states; it handles error models automatically.',
          ),
          Milestone(
            id: 'fl_m4',
            title: 'APIs & Backend Services',
            description: 'Connect databases, authentication schemas, and handle rest REST client integrations.',
            skills: ['Http client requests', 'Supabase Auth & Tables', 'Firebase integration', 'SharedPreferences caching'],
            studyTip: 'Implement offline-first caches using SQLite/Hive and sync with Supabase when online.',
          ),
          Milestone(
            id: 'fl_m5',
            title: 'Testing & Release Deploy',
            description: 'Write automated unit tests, UI golden tests, and configure CI/CD compile scripts.',
            skills: ['Unit testing providers', 'Widget Test pump', 'Golden UI screen tests', 'Codemagic CI/CD pipelines'],
            studyTip: 'Write golden tests to verify pixel-perfect designs across multiple device aspect ratios.',
          ),
        ],
      ),
      Roadmap(
        id: 'react',
        title: 'React Web Developer',
        description: 'Build responsive, fast web interfaces using functional React paradigms.',
        icon: 'web',
        milestones: [
          Milestone(
            id: 'rc_m1',
            title: 'JavaScript & TypeScript',
            description: 'Understand ES6+ syntax, asynchronous event loops, and strict type compiler bindings.',
            skills: ['Arrow functions & Destructuring', 'Async / Await loops', 'TS Types & Interfaces', 'Strict compiles'],
            studyTip: 'Using TypeScript interfaces for prop validation reduces runtime crash rates significantly.',
          ),
          Milestone(
            id: 'rc_m2',
            title: 'React Foundations',
            description: 'Master component lifecycles, virtual DOM updates, hooks, and local state management.',
            skills: ['JSX markup rules', 'useState & useEffect hooks', 'Props drilling patterns', 'Virtual DOM diffing'],
            studyTip: 'Always pass dependencies arrays to useEffect to prevent infinite rendering loops.',
          ),
          Milestone(
            id: 'rc_m3',
            title: 'Advanced State & Routing',
            description: 'Implement global state management, server component parameters, and web route controllers.',
            skills: ['Redux Toolkit frameworks', 'React Context fallback', 'Next.js app routing', 'Middleware hooks'],
            studyTip: 'Next.js App Router relies on Server Components by default. Label client scripts with "use client".',
          ),
          Milestone(
            id: 'rc_m4',
            title: 'CSS & Styling Frameworks',
            description: 'Learn modern visual engines, responsive style tokens, and layout guidelines.',
            skills: ['CSS Modules approach', 'TailwindCSS configurations', 'Styled Components', 'Framer Motion triggers'],
            studyTip: 'Leverage Tailwind utilities to easily maintain responsive margins across layout sections.',
          ),
        ],
      ),
      Roadmap(
        id: 'python',
        title: 'Python Backend Engineer',
        description: 'Design backends, rest APIs, data scrapers, and database models using Python.',
        icon: 'code',
        milestones: [
          Milestone(
            id: 'py_m1',
            title: 'Python Core Concepts',
            description: 'Write PEP-8 standard code, manage scope structures, exceptions, and lists.',
            skills: ['Decorators & Generators', 'Lists comprehension', 'Error try-except traps', 'Multi-thread operations'],
            studyTip: 'Understand GIL (Global Interpreter Lock) constraints when managing multi-threaded algorithms.',
          ),
          Milestone(
            id: 'py_m2',
            title: 'Backend Frameworks',
            description: 'Configure routing systems, web serializers, and middleware parameters.',
            skills: ['Django App models', 'FastAPI async routing', 'Flask simple servers', 'DRF serializers'],
            studyTip: 'FastAPI supports async/await natively. Use async endpoints to improve response performance.',
          ),
          Milestone(
            id: 'py_m3',
            title: 'Databases & ORM',
            description: 'Define relational database links, migration files, and execute optimization scripts.',
            skills: ['SQLAlchemy queries', 'PostgreSQL indexing', 'Alembic migration tables', 'Redis server cache'],
            studyTip: 'Avoid N+1 query patterns in Django ORM by fetching objects via select_related/prefetch_related.',
          ),
        ],
      ),
      Roadmap(
        id: 'java',
        title: 'Java Backend Developer',
        description: 'Build enterprise-grade REST APIs, JVM architectures, and secure server applications.',
        icon: 'terminal',
        milestones: [
          Milestone(
            id: 'jv_m1',
            title: 'Java OOP Core',
            description: 'Understand JVM execution layers, collections, generics, and concurrent programming.',
            skills: ['Java Collections API', 'Generics declarations', 'Multithreading & Executor', 'Streams API lambda'],
            studyTip: 'Java Streams are excellent for declarative collection manipulation. Avoid mutating state inside streams.',
          ),
          Milestone(
            id: 'jv_m2',
            title: 'Spring Boot Bootstrapping',
            description: 'Learn dependency injections, auto-configuration systems, and rest APIs.',
            skills: ['IOC & DI concepts', 'Spring REST Controller', 'Spring Boot Autoconfig', 'Actuator monitors'],
            studyTip: 'Utilize Constructor Injection over Field Injection (@Autowired) for better testability.',
          ),
          Milestone(
            id: 'jv_m3',
            title: 'Data Access & Security',
            description: 'Implement database connection pools, ORMs, and secure REST endpoints.',
            skills: ['Hibernate JPA mapping', 'Spring Data JPA repositories', 'Spring Security filters', 'JWT auth tokens'],
            studyTip: 'Spring Security handles token validation filters. Secure endpoint rules inside SecurityFilterChain.',
          ),
        ],
      ),
      Roadmap(
        id: 'fullstack',
        title: 'Full Stack Engineer',
        description: 'Master both client and server development, database modeling, and deployment architectures.',
        icon: 'layers',
        milestones: [
          Milestone(
            id: 'fs_m1',
            title: 'Frontend Foundations',
            description: 'Construct responsive client applications using modern UI libraries.',
            skills: ['HTML5 & CSS3 layout', 'ES6 JavaScript basics', 'React components state', 'Responsive flexbox'],
            studyTip: 'Understand the box-model in CSS. Use box-sizing: border-box universally to simplify sizing.',
          ),
          Milestone(
            id: 'fs_m2',
            title: 'Server & API Foundations',
            description: 'Setup backend servers, process HTTP requests, and write database model structures.',
            skills: ['Node.js runtime config', 'Express router endpoints', 'REST API definitions', 'JWT session tokens'],
            studyTip: 'Use environment variables to hide database connection strings and sensitive JWT keys.',
          ),
          Milestone(
            id: 'fs_m3',
            title: 'Database Systems',
            description: 'Map relational and document data, build aggregation pipelines, and cache logs.',
            skills: ['PostgreSQL relation tables', 'MongoDB collection logs', 'Mongoose ORM scripts', 'Redis cache indexes'],
            studyTip: 'SQL databases are ideal for transactions. NoSQL document collections are suited for high write-loads.',
          ),
        ],
      ),
    ];
  }
}

final roadmapProvider = StateNotifierProvider<RoadmapNotifier, List<Roadmap>>((ref) {
  return RoadmapNotifier();
});

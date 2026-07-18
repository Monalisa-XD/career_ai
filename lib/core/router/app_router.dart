import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../screens/auth/onboarding_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/resume/resume_screen.dart';
import '../../screens/interview/interview_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/navigation/nav_shell.dart';
import '../../screens/roadmap/roadmap_list_screen.dart';
import '../../screens/roadmap/roadmap_detail_screen.dart';
import '../../screens/bookmark/bookmark_screen.dart';
import '../../screens/advisor/career_advisor_screen.dart';
import '../../screens/cover_letter/cover_letter_screen.dart';
import '../../screens/resume_builder/resume_builder_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _dashboardNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final GlobalKey<NavigatorState> _resumeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'resume');
final GlobalKey<NavigatorState> _interviewNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'interview');
final GlobalKey<NavigatorState> _profileNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/onboarding',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _dashboardNavigatorKey,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'roadmaps',
                    builder: (context, state) => const RoadmapListScreen(),
                  ),
                  GoRoute(
                    path: 'roadmaps/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return RoadmapDetailScreen(roadmapId: id);
                    },
                  ),
                  GoRoute(
                    path: 'bookmarks',
                    builder: (context, state) => const BookmarkScreen(),
                  ),
                  GoRoute(
                    path: 'resume-builder',
                    builder: (context, state) => const ResumeBuilderScreen(),
                  ),
                  GoRoute(
                    path: 'career-advisor',
                    builder: (context, state) => const CareerAdvisorScreen(),
                  ),
                  GoRoute(
                    path: 'cover-letter',
                    builder: (context, state) => const CoverLetterScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _resumeNavigatorKey,
            routes: [
              GoRoute(
                path: '/resumes',
                builder: (context, state) => const ResumeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _interviewNavigatorKey,
            routes: [
              GoRoute(
                path: '/interviews',
                builder: (context, state) => const InterviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

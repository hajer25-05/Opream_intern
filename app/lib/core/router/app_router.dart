import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/screens/activate_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/attendance/presentation/screens/take_attendance_screen.dart';
import '../../features/home/presentation/screens/mentor_home_screen.dart';
import '../../features/attendance/presentation/screens/attendance_scan_screen.dart';
import '../../features/attendance/presentation/screens/student_attendance_screen.dart';
import '../../features/reports/presentation/screens/mentor_reports_screen.dart';
import '../../features/sessions/presentation/screens/mentor_sessions_screen.dart';
import '../../features/placements/presentation/screens/mentor_students_screen.dart';
import '../../features/placements/presentation/screens/student_details_screen.dart';
import '../../features/tasks/presentation/screens/mentor_tasks_screen.dart';
import '../../features/applications/presentation/screens/application_details_screen.dart';
import '../../features/applications/presentation/screens/applications_screen.dart';
import '../../features/exams/presentation/screens/exam_intro_screen.dart';
import '../../features/exams/presentation/screens/exam_result_screen.dart';
import '../../features/exams/presentation/screens/exam_take_screen.dart';
import '../../features/exams/presentation/screens/exams_screen.dart';
import '../../features/home/presentation/screens/student_home_screen.dart';
import '../../features/internships/presentation/screens/internship_detail_screen.dart';
import '../../features/internships/presentation/screens/internships_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../shared/widgets/app_shell.dart';
import 'routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Bridges Riverpod auth state to GoRouter's refreshListenable.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final listenable = _AuthListenable(ref);
  ref.onDispose(listenable.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: listenable,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final onAuthRoute = Routes.isAuthRoute(loc);

      if (auth.status == AuthStatus.unknown) {
        return loc == Routes.splash ? null : Routes.splash;
      }
      if (auth.status == AuthStatus.unauthenticated) {
        return onAuthRoute ? null : Routes.login;
      }
      // Authenticated
      final home = auth.isMentor ? Routes.mentorHome : Routes.studentHome;
      if (onAuthRoute || loc == Routes.splash) return home;
      if (auth.isMentor && loc.startsWith('/s/')) return home;
      if (auth.isStudent && loc.startsWith('/m/')) return home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),

      // ---------------------------------------------------------- Auth
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.activate,
        builder: (_, s) =>
            ActivateScreen(token: s.uri.queryParameters['token']),
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (_, s) => ActivateScreen(
          token: s.uri.queryParameters['token'],
          isReset: true,
        ),
      ),

      // ---------------------------------------------------------- Common
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/chat/:threadId',
        builder: (_, s) => ChatScreen(
          threadId: s.pathParameters['threadId']!,
          title: s.uri.queryParameters['title'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.studentAttendance,
        builder: (_, _) => const StudentAttendanceScreen(),
        routes: [
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'scan',
            builder: (_, s) => AttendanceScanScreen(
              sessionId: s.uri.queryParameters['sessionId'],
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/exam/:id/take',
        builder: (_, s) => ExamTakeScreen(examId: s.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/exam/:id/result',
        builder: (_, s) => ExamResultScreen(examId: s.pathParameters['id']!),
      ),

      // ---------------------------------------------------------- Student
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(shell: shell, tabs: studentTabs),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.studentHome,
                builder: (_, _) => const StudentHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.studentExams,
                builder: (_, _) => const ExamsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, s) =>
                        ExamIntroScreen(examId: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.studentInternships,
                builder: (_, _) => const InternshipsListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => InternshipDetailScreen(
                      opportunityId: s.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.studentApplications,
                builder: (_, _) => const ApplicationsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => ApplicationDetailsScreen(
                      applicationId: s.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.studentProfile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // ---------------------------------------------------------- Mentor
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(shell: shell, tabs: mentorTabs),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mentorHome,
                builder: (_, _) => const MentorHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mentorStudents,
                builder: (_, _) => const MentorStudentsScreen(),
                routes: [
                  GoRoute(
                    path: ':placementId',
                    builder: (_, s) => StudentDetailsScreen(
                      placementId: s.pathParameters['placementId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mentorSessions,
                builder: (_, _) => const MentorSessionsScreen(),
                routes: [
                  GoRoute(
                    path: ':id/attendance',
                    builder: (_, s) => TakeAttendanceScreen(
                      sessionId: s.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mentorTasks,
                builder: (_, _) => const MentorTasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mentorReports,
                builder: (_, _) => const MentorReportsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

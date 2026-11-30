import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opream/features/home/presentation/providers/student_home_providers.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/placements/domain/entities/student_ref.dart';
import 'package:opream/features/sessions/domain/entities/training_session.dart';
import 'package:opream/features/applications/domain/entities/application.dart';
import 'package:opream/features/internships/domain/entities/opportunity.dart';
import 'package:opream/core/router/routes.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/notifications/domain/entities/app_notification.dart';
import 'package:opream/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:opream/features/home/presentation/screens/student_home_screen.dart';
import 'package:opream/features/applications/presentation/providers/applications_providers.dart';
import 'package:opream/features/internships/presentation/providers/internships_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

final _designOpportunities = [
  Opportunity(
    id: 'o1',
    title: 'Software Development Intern',
    companyName: 'Tech Solutions',
    location: 'Cairo',
    workMode: 'Remote',
    employmentType: 'FULL_TIME',
  ),
  Opportunity(
    id: 'o2',
    title: 'Data Analysis Intern',
    companyName: 'Global Tech',
    location: 'Giza',
    workMode: 'hybrid',
    employmentType: 'Full time',
  ),
  Opportunity(id: 'o3', title: 'Hidden third', companyName: 'X'),
];

final _designApplications = [
  Application(
    id: 'a1',
    status: 'UnderReview',
    title: 'Frontend Development Intern',
    companyName: 'Tech Solutions',
  ),
];

/// Pinned clock: Wed Apr 15 2026, 09:30.
final _now = DateTime(2026, 4, 15, 9, 30);
DateTime _clock() => _now;

final _activePlacement = Placement(
  id: 'p1',
  student: StudentRef(id: 's1', name: 'Sama Ahmed'),
  status: 'ACTIVE',
  companyName: 'Tech Solutions',
  opportunityTitle: 'Frontend Development Intern',
);

List<TrainingSession> _todaySessions({String title = 'Frontend Team Standup'}) => [
  // Already over at 09:30 -> skipped.
  TrainingSession(
    id: 'sess0',
    title: 'Onboarding',
    startTime: DateTime(2026, 4, 15, 8),
    endTime: DateTime(2026, 4, 15, 9),
  ),
  // Cancelled -> skipped.
  TrainingSession(
    id: 'sessX',
    title: 'Cancelled sync',
    startTime: DateTime(2026, 4, 15, 9, 45),
    endTime: DateTime(2026, 4, 15, 10),
    status: 'CANCELLED',
  ),
  TrainingSession(
    id: 'sess2',
    title: 'Code review',
    startTime: DateTime(2026, 4, 15, 14),
    endTime: DateTime(2026, 4, 15, 15),
  ),
  // Next one (listed out of order on purpose).
  TrainingSession(
    id: 'sess1',
    title: title,
    startTime: DateTime(2026, 4, 15, 10),
    endTime: DateTime(2026, 4, 15, 11),
  ),
];

List<Override> _data({
  Placement? placement,
  List<TrainingSession> sessions = const [],
  List<Opportunity>? opportunities,
  List<Application>? applications,
}) => [
  opportunitiesProvider.overrideWith((ref) async => opportunities ?? _designOpportunities),
  myApplicationsProvider.overrideWith((ref) async => applications ?? _designApplications),
  notificationsProvider.overrideWith((ref) async => <AppNotification>[]),
  studentHomeActivePlacementProvider.overrideWith((ref) async => placement),
  studentHomeDaySessionsProvider.overrideWith((ref, day) async {
    // The screen must ask for the pinned day, not the wall clock.
    expect(day, DateTime(2026, 4, 15));
    return sessions;
  }),
];

void main() {
  testWidgets('student_home matches design (no active placement)', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      StudentHomeScreen(now: _clock),
      name: 'student_home',
      height: 844,
      navTabs: studentTabs,
      navIndex: 0,
      overrides: [...overrides, ..._data()],
    );
    expect(find.text("Today's training"), findsNothing);
  });

  testWidgets('student_home with today\'s training', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      StudentHomeScreen(now: _clock),
      name: 'student_home_with_training',
      height: 844,
      navTabs: studentTabs,
      navIndex: 0,
      overrides: [...overrides, ..._data(placement: _activePlacement, sessions: _todaySessions())],
    );
    expect(find.text("Today's training"), findsOneWidget);
    expect(find.text('Frontend Team Standup'), findsOneWidget);
    expect(find.text('10:00 AM – 11:00 AM'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);
  });

  testWidgets('student_home active placement, no more sessions today', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      StudentHomeScreen(now: () => DateTime(2026, 4, 15, 18)),
      name: 'student_home_training_done',
      height: 844,
      navTabs: studentTabs,
      navIndex: 0,
      overrides: [...overrides, ..._data(placement: _activePlacement, sessions: _todaySessions())],
    );
    expect(find.text('No more sessions today'), findsOneWidget);
    expect(find.text('Check in'), findsNothing);
  });

  testWidgets('student_home empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await renderScreen(
      tester,
      StudentHomeScreen(now: _clock),
      name: 'student_home_empty',
      height: 844,
      navTabs: studentTabs,
      navIndex: 0,
      overrides: [
        ...overrides,
        ..._data(opportunities: const [], applications: const []),
      ],
    );
  });

  testWidgets('student_home training card navigation', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await loadAppFonts();
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => StudentHomeScreen(now: _clock)),
        GoRoute(
          path: Routes.studentAttendance,
          builder: (_, _) => const Scaffold(body: Text('ATTENDANCE_SCREEN')),
          routes: [
            GoRoute(
              path: 'scan',
              builder: (_, s) => Scaffold(body: Text('SCAN ${s.uri.queryParameters['sessionId']}')),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [...overrides, ..._data(placement: _activePlacement, sessions: _todaySessions())],
        child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(find.text('SCAN sess1'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Frontend Team Standup'));
    await tester.pumpAndSettle();
    expect(find.text('ATTENDANCE_SCREEN'), findsOneWidget);
  });

  testWidgets('student_home training card does not overflow at 320 px', (tester) async {
    final overrides = await baseOverrides(user: fakeStudent());
    await loadAppFonts();
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...overrides,
          ..._data(
            placement: _activePlacement,
            sessions: _todaySessions(
              title: 'Advanced Flutter architecture workshop with the platform team',
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(320, 900), textScaler: TextScaler.linear(1.2)),
            child: StudentHomeScreen(now: _clock),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Check in'), findsOneWidget);
  });

  test('active placement check rejects inactive statuses', () {
    for (final s in ['ACTIVE', 'Active', 'APPROVED', 'ongoing', 'IN_PROGRESS']) {
      expect(studentHomeIsActivePlacement(s), isTrue, reason: s);
    }
    for (final s in ['', 'INACTIVE', 'Not Active', 'DEACTIVATED', 'COMPLETED', 'CANCELLED']) {
      expect(studentHomeIsActivePlacement(s), isFalse, reason: s);
    }
  });
}

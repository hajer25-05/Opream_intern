import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/attendance/data/models/attendance_models.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/placements/domain/entities/student_ref.dart';
import 'package:opream/features/sessions/domain/entities/training_session.dart';
import 'package:opream/features/placements/presentation/providers/placements_providers.dart';
import 'package:opream/features/sessions/presentation/providers/sessions_providers.dart';
import 'package:opream/features/sessions/presentation/screens/mentor_sessions_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

// Design week: Mon 26 – Fri 30 October 2026, "today" = Tue 27, 13:25
// (35 minutes before the 02:00 PM session).
final _now = DateTime(2026, 10, 27, 13, 25);

StudentRef _s(String id, String name) => StudentRef(id: id, name: name);

// The header's "Beni Suef" comes from the sessions' branch (not a room):
// `{branch: {id: 'b1', name: 'Beni Suef'}}`.
const _branchName = 'Beni Suef';
const _branchGeofence = SessionGeofence(branchId: 'b1');

List<TrainingSession> _designSessions({String track = 'Frontend'}) {
  final completed = <TrainingSession>[
    for (var i = 0; i < 10; i++)
      TrainingSession(
        id: 'mon$i',
        title: 'Morning Stand-up ${i + 1}',
        startTime: DateTime(2026, 10, 26, 8 + i % 8, 0),
        endTime: DateTime(2026, 10, 26, 8 + i % 8, 30),
        status: 'completed',
        branchName: _branchName,
        geofence: _branchGeofence,
      ),
    for (var i = 0; i < 4; i++)
      TrainingSession(
        id: 'tue$i',
        title: 'Check-in ${i + 1}',
        startTime: DateTime(2026, 10, 27, 8 + i, 0),
        endTime: DateTime(2026, 10, 27, 8 + i, 30),
        status: 'completed',
        branchName: _branchName,
        geofence: _branchGeofence,
      ),
  ];
  return [
    // Room-located session listed first: must not become the header location.
    TrainingSession(
      id: 'review',
      title: 'Weekly Code Review',
      startTime: DateTime(2026, 10, 29, 16, 0),
      endTime: DateTime(2026, 10, 29, 17, 0),
      status: 'scheduled',
      trackLabel: 'Backend Cohort A',
      attendeeCount: 6,
      location: 'Virtual Room #102',
      description: 'REST API architecture, token auth implementation & error handler middleware.',
    ),
    ...completed,
    TrainingSession(
      id: 'today',
      title: 'Frontend Group C-Weekly',
      startTime: DateTime(2026, 10, 27, 14, 0),
      endTime: DateTime(2026, 10, 27, 14, 45),
      status: 'scheduled',
      trackLabel: track,
      attendees: [_s('a', 'Ahmed Ali'), _s('z', 'Ziad Hassan'), _s('sa', 'Sara Mahmoud')],
      branchName: _branchName,
      geofence: _branchGeofence,
    ),
    TrainingSession(
      id: 'omar',
      title: '1-on-1 Performance Consultation',
      startTime: DateTime(2026, 10, 28, 11, 30),
      endTime: DateTime(2026, 10, 28, 12, 0),
      status: 'scheduled',
      placementId: 'p-omar',
      attendees: [_s('o', 'Omar Mohamed')],
      description: 'Addressing low attendance & task backlog in Web Architecture module.',
    ),
  ];
}

Future<List<Override>> _overrides({String track = 'Frontend'}) async => [
  ...await baseOverrides(user: fakeMentor()),
  mentorSessionsClockProvider.overrideWithValue(() => _now),
  mentorSessionsProvider.overrideWith((ref, w) async => _designSessions(track: track)),
  mentorPlacementsProvider.overrideWith(
    (ref) async => [Placement(id: 'p-omar', student: _s('o', 'Omar Mohamed'), status: 'Active', attendanceRate: 45)],
  ),
  mentorSessionRosterProvider.overrideWith(
    (ref, id) async => sessionAttendeesFromJson(id == 'today'
        ? [
            {
              'student': {'id': 'a', 'name': 'Ahmed Ali'},
              'status': 'present',
            },
            {
              'student': {'id': 'z', 'name': 'Ziad Hassan'},
              'status': 'present',
            },
            {
              'student': {'id': 'sa', 'name': 'Sara Mahmoud'},
              'status': 'late',
            },
          ]
        : <Map<String, dynamic>>[]),
  ),
];

void main() {
  testWidgets('mentor_sessions matches design', (tester) async {
    await renderScreen(
      tester,
      const MentorSessionsScreen(),
      name: 'mentor_sessions',
      height: 1165,
      navTabs: mentorTabs,
      navIndex: 2,
      overrides: [...await _overrides()],
    );
    expect(find.text('Beni Suef'), findsOneWidget);
    expect(find.text('Starts in 35 mins'), findsOneWidget);
    // Attendance entry point on the Today card.
    expect(find.text('Take Attendance'), findsOneWidget);

    // Completed tab state: the most recent completed session of the day is featured.
    await tester.tap(find.text('Completed (14)'));
    await tester.pumpAndSettle();
    expect(find.text('Check-in 4'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_sessions_completed.png'));
  });

  testWidgets('mentor_sessions narrow 320 px, long track name', (tester) async {
    await renderScreen(
      tester,
      const MentorSessionsScreen(),
      name: 'mentor_sessions_long_track',
      height: 1200,
      navTabs: mentorTabs,
      navIndex: 2,
      overrides: [...await _overrides(track: 'Frontend Engineering and User Experience Advanced')],
    );
    tester.view.physicalSize = const Size(320, 1200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_sessions_320.png'));
  });

  testWidgets('mentor_sessions empty week', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(
      tester,
      const MentorSessionsScreen(),
      name: 'mentor_sessions_empty',
      height: 844,
      navTabs: mentorTabs,
      navIndex: 2,
      overrides: [
        ...overrides,
        mentorSessionsClockProvider.overrideWithValue(() => _now),
        mentorSessionsProvider.overrideWith((ref, w) async => <TrainingSession>[]),
        mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
      ],
    );
  });
}

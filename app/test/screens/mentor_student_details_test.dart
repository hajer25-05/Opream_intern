import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/placements/domain/entities/student_ref.dart';
import 'package:opream/features/placements/domain/entities/mentor_note.dart';
import 'package:opream/features/sessions/domain/entities/training_session.dart';
import 'package:opream/features/attendance/domain/entities/attendance_record.dart';
import 'package:opream/features/reports/domain/entities/daily_report.dart';
import 'package:opream/features/tasks/domain/entities/task_item.dart';
import 'package:opream/features/tasks/domain/entities/task_submission.dart';
import 'package:opream/features/placements/data/models/placement_models.dart';
import 'package:opream/features/placements/presentation/providers/placements_providers.dart';
import 'package:opream/features/reports/presentation/providers/reports_providers.dart';
import 'package:opream/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:opream/features/sessions/presentation/providers/sessions_providers.dart';
import 'package:opream/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:opream/features/placements/presentation/screens/student_details_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

/// Pinned clock so goldens are deterministic.
final _now = DateTime(2026, 11, 26, 10);
DateTime _clock() => _now;

class _FakeNotes extends MentorNotesController {
  _FakeNotes(this.initial);
  final Map<String, MentorNote> initial;
  @override
  Map<String, MentorNote> build() => initial;
}

Placement _designPlacement({String status = 'Active', String name = 'Ahmed Mohamed'}) {
  // Week 7 of 12.
  final start = DateTime(_now.year, _now.month, _now.day).subtract(const Duration(days: 6 * 7 + 2));
  final end = start.add(const Duration(days: 12 * 7));
  return placementFromJson({
    'id': 'p1',
    'status': status,
    'student': {
      'id': 's1',
      'name': name,
      'department': 'Computer Science',
      'level': 'Senior Year',
      'universityId': 'NUB-2026-221050245',
    },
    'company': {'name': 'Tech Solutions'},
    'opportunity': {'id': 'o1', 'title': 'Frontend Development Intern'},
    'track': 'Frontend',
    'supervisor': {'name': 'Eng. Tamer Hosny'},
    'mentor': {'name': 'Dr. Ahmed'},
    'season': {'title': 'NUB Fall Term'},
    'startDate': start.toIso8601String(),
    'endDate': end.toIso8601String(),
    'performanceScore': 88,
    'assessmentScore': 92,
  });
}

List<AttendanceRecord> _attendance() => [
  for (var i = 0; i < 32; i++) AttendanceRecord(id: 'a$i', status: i < 24 ? 'Present' : 'Absent'),
];

/// Day offsets from the pinned clock: a dated past session, "Yesterday"
/// (Completed), "Today" 11:00 (still Upcoming at 10:00) and "Tomorrow".
const _sessionDays = [-3, -1, 0, 1];

List<TrainingSession> _sessions() {
  return [
    for (var i = 0; i < 4; i++)
      TrainingSession(
        id: 'ss$i',
        title: ['Weekly 1:1 check-in', 'Code review: dashboard', 'Sprint planning', 'Mid-term prep'][i],
        startTime: _now.add(Duration(days: _sessionDays[i], hours: 1)),
        endTime: _now.add(Duration(days: _sessionDays[i], hours: 1, minutes: 30)),
        location: 'Tech Solutions HQ',
      ),
  ];
}

List<TaskItem> _tasks() => [
  TaskItem(id: 't1', title: 'React State Architecture Deck', maxScore: 10, dueDate: DateTime(2026, 10, 24)),
  for (var i = 2; i <= 10; i++) TaskItem(id: 't$i', title: 'Task $i', maxScore: 10, dueDate: DateTime(2026, 9, i * 2)),
];

List<DailyReport> _reports() => [
  for (var i = 0; i < 7; i++)
    DailyReport(
      id: 'r$i',
      student: StudentRef(id: 's1', name: 'Ahmed Mohamed'),
      date: DateTime(2026, 11, 20 - i),
      summary: 'Worked on the dashboard components and state management.',
      hoursWorked: 6,
      status: i < 5 ? 'Approved' : 'Pending',
    ),
];

List<TaskSubmission> _submissions(String taskId) => taskId == 't1'
    ? [
        TaskSubmission(
          id: 'sub1',
          taskId: 't1',
          student: StudentRef(id: 's1', name: 'Ahmed Mohamed'),
          taskTitle: 'React State Architecture Deck',
          submittedAt: DateTime(2026, 10, 24, 14),
          status: 'Graded',
          score: 9.5,
        ),
      ]
    : const [];

Future<void> _render(
  WidgetTester tester, {
  required String name,
  bool empty = false,
  String? tab,
  double? width,
  String status = 'Active',
  String studentName = 'Ahmed Mohamed',
}) async {
  // Tab cases first render the untapped screen, which is pixel-identical to
  // the base / empty golden, so they compare against that file instead of
  // writing a duplicate.
  final initialGolden = tab == null ? name : (empty ? 'mentor_student_details_empty' : 'mentor_student_details');
  final overrides = await baseOverrides(user: fakeMentor());
  final notes = empty
      ? <String, MentorNote>{}
      : {
          'p1': MentorNote(
            'Ahmed shows great initiative with TypeScript and component reusability. Needs to polish async '
            'state debugging before the mid-term faculty review next Tuesday.',
            _now.subtract(const Duration(days: 2, hours: 1)),
          ),
        };
  await renderScreen(
    tester,
    width == null
        ? const StudentDetailsScreen(placementId: 'p1', now: _clock)
        : Center(
            child: SizedBox(
              width: width,
              child: const StudentDetailsScreen(placementId: 'p1', now: _clock),
            ),
          ),
    name: initialGolden,
    height: 1124,
    navTabs: mentorTabs,
    navIndex: 1,
    overrides: [
      ...overrides,
      placementProvider.overrideWith(
        (ref, id) async => empty
            ? placementFromJson({
                'id': 'p1',
                'status': 'Active',
                'student': {'id': 's1', 'name': 'Kareem Hassan', 'department': 'CS', 'universityId': '20210488'},
                'company': {'name': 'Tech Solutions'},
                'track': 'Backend',
              })
            : _designPlacement(status: status, name: studentName),
      ),
      placementAttendanceProvider.overrideWith((ref, id) async => empty ? <AttendanceRecord>[] : _attendance()),
      placementSessionsProvider.overrideWith((ref, id) async => empty ? <TrainingSession>[] : _sessions()),
      placementTasksProvider.overrideWith((ref, id) async => empty ? <TaskItem>[] : _tasks()),
      placementReportsProvider.overrideWith((ref, id) async => empty ? <DailyReport>[] : _reports()),
      taskSubmissionsProvider.overrideWith((ref, id) async => _submissions(id)),
      mentorNotesProvider.overrideWith(() => _FakeNotes(notes)),
    ],
  );
  if (tab != null) {
    await tester.tap(find.textContaining(tab).first);
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await expectLater(find.byType(StudentDetailsScreen), matchesGoldenFile('goldens/${name}_after.png'));
  }
}

void main() {
  testWidgets('mentor_student_details matches design', (tester) async {
    await _render(tester, name: 'mentor_student_details');
  });

  testWidgets('mentor_student_details empty data', (tester) async {
    await _render(tester, name: 'mentor_student_details_empty', empty: true);
  });

  testWidgets('mentor_student_details narrow 320 with long name and pending status', (tester) async {
    await _render(
      tester,
      name: 'mentor_student_details_narrow',
      width: 320,
      status: 'pending_company_confirmation',
      studentName: 'Abdelrahman Mohamed Abdelaziz',
    );
  });

  testWidgets('mentor_student_details tasks tab', (tester) async {
    await _render(tester, name: 'mentor_student_details_tasks', tab: 'Tasks');
  });

  testWidgets('mentor_student_details sessions tab with data (pinned Today/Tomorrow/Completed)', (tester) async {
    await _render(tester, name: 'mentor_student_details_sessions', tab: 'Sessions');
    expect(find.textContaining('Today'), findsOneWidget);
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    expect(find.textContaining('Yesterday'), findsOneWidget);
    expect(find.text('Completed'), findsNWidgets(2));
    expect(find.text('Upcoming'), findsNWidgets(2));
  });

  testWidgets('mentor_student_details sessions tab (empty)', (tester) async {
    await _render(tester, name: 'mentor_student_details_sessions_empty', empty: true, tab: 'Sessions');
  });
}

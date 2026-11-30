import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/attendance/domain/entities/attendance_record.dart';
import 'package:opream/features/reports/data/models/report_models.dart';
import 'package:opream/features/reports/domain/entities/daily_report.dart';
import 'package:opream/features/reports/domain/entities/mentor_report_entry.dart';
import 'package:opream/features/tasks/domain/entities/task_item.dart';
import 'package:opream/features/tasks/domain/entities/task_submission.dart';
import 'package:opream/features/tasks/domain/entities/mentor_task_entry.dart';
import 'package:opream/features/placements/data/models/placement_models.dart';
import 'package:opream/features/placements/presentation/providers/placements_providers.dart';
import 'package:opream/features/reports/presentation/providers/reports_providers.dart';
import 'package:opream/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:opream/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:opream/features/reports/presentation/screens/mentor_reports_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

/// Fixed "today" so the goldens never depend on the run date (a Thursday).
final _today = DateTime(2026, 10, 29, 10);

DateTime _monday(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));

Placement _p(String id, String name, String company, num attendance, DateTime start, {String gender = 'male'}) =>
    placementFromJson({
      'id': id,
      'status': 'Active',
      'student': {'id': 's$id', 'name': name, 'gender': gender},
      'company': {'name': company},
      'attendanceRate': attendance,
      'performanceScore': 94,
      'startDate': start.toIso8601String(),
    });

DailyReport _report(String id, Placement p, DateTime date, num hours, String status, {DateTime? reviewedAt}) =>
    dailyReportFromJson({
      'id': id,
      'student': {'id': p.student.id, 'name': p.student.name},
      'placementId': p.id,
      'date': date.toIso8601String(),
      'hoursWorked': hours,
      'status': status,
      'summary': 'Worked on the onboarding flow and fixed review comments.',
      'reviewedAt': ?reviewedAt?.toIso8601String(),
    });

void main() {
  final clock = mentorReportsClockProvider.overrideWithValue(() => _today);

  // The design shows week 7 of the cycle as the current week:
  // start = Mon Sep 14 2026, today = Thu Oct 29 2026 (week 7, Fall 2026).
  final start = _monday(_today).subtract(const Duration(days: 42));
  DateTime weekDay(int week, int dayOffset) => start.add(Duration(days: (week - 1) * 7 + dayOffset));

  // Avg placement attendance 81.4%; two at-risk students (< 60%).
  final placements = [
    _p('1', 'Ahmed Mohamed', 'Tech Solutions', 92, start),
    _p('2', 'Nour Khaled', 'Apex Systems', 95, start, gender: 'female'),
    _p('3', 'Sara Ali', 'Global Tech', 55, start, gender: 'female'),
    _p('4', 'Omar Mohamed', 'Creative Studio', 59, start),
    _p('5', 'Youssef Adel', 'Tech Solutions', 93.4, start),
    _p('6', 'Mariam Hany', 'Global Tech', 94, start, gender: 'female'),
  ];
  final ahmed = placements[0];
  final nour = placements[1];

  final reports = <MentorReportEntry>[
    // Ahmed: week 7 pending (38 hrs); his week 6 log is already signed.
    for (final (i, h) in [8, 8, 8, 7, 7].indexed)
      MentorReportEntry(report: _report('a7$i', ahmed, weekDay(7, i), h, 'Pending'), placement: ahmed),
    MentorReportEntry(
      report: _report('a6', ahmed, weekDay(6, 2), 6, 'Accepted', reviewedAt: weekDay(6, 4)),
      placement: ahmed,
    ),
    // Nour: week 7 approved, stamped on Tuesday.
    for (final i in [0, 1, 2])
      MentorReportEntry(
        report: _report('n7$i', nour, weekDay(7, i), 8, 'Accepted',
            reviewedAt: weekDay(7, 1).add(const Duration(hours: 10))),
        placement: nour,
      ),
  ];

  // 22 of 24 tasks submitted -> 92%.
  final tasks = [
    for (var i = 0; i < 24; i++)
      MentorTaskEntry(
        task: TaskItem(id: 't$i', title: 'Task $i'),
        placement: placements[i % placements.length],
        submissions: i < 22
            ? [TaskSubmission(id: 'sub$i', taskId: 't$i', student: placements[i % placements.length].student)]
            : const [],
      ),
  ];

  // Weekly presence (placement 1): Wk4 17/20, Wk5 7/9, Wk6 22/25, Wk7 23/28.
  List<AttendanceRecord> week(int w, int present, int total) => [
        for (var i = 0; i < total; i++)
          AttendanceRecord(id: 'w$w-$i', status: i < present ? 'Present' : 'Absent', date: weekDay(w, 0)),
      ];
  final attendance = [...week(4, 17, 20), ...week(5, 7, 9), ...week(6, 22, 25), ...week(7, 23, 28)];

  testWidgets('mentor_reports matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorReportsScreen(),
        name: 'mentor_reports',
        height: 1133,
        navTabs: mentorTabs,
        navIndex: 4,
        overrides: [
          ...overrides,
          clock,
          mentorPlacementsProvider.overrideWith((ref) async => placements),
          mentorReportEntriesProvider.overrideWith((ref) async => reports),
          mentorTaskEntriesProvider.overrideWith((ref) async => tasks),
          placementAttendanceProvider.overrideWith((ref, id) async => id == '1' ? attendance : <AttendanceRecord>[]),
        ]);

    expect(find.text('Semester 1 - Fall 2026'), findsOneWidget);
    expect(find.text('Week 7 Active'), findsOneWidget);
    // Pill count == number of pending cards the mentor can act on.
    expect(find.text('Pending Signature'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // Eye button opens the log sheet with the review actions.
    await tester.tap(find.bySemanticsLabel('View log'));
    await tester.pumpAndSettle();
    expect(find.text('Request changes'), findsOneWidget);
  });

  testWidgets('mentor_reports fits 320–430 px without overflow', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorReportsScreen(),
        name: 'mentor_reports',
        height: 1133,
        navTabs: mentorTabs,
        navIndex: 4,
        overrides: [
          ...overrides,
          clock,
          mentorPlacementsProvider.overrideWith((ref) async => placements),
          mentorReportEntriesProvider.overrideWith((ref) async => reports),
          mentorTaskEntriesProvider.overrideWith((ref) async => tasks),
          placementAttendanceProvider.overrideWith((ref, id) async => id == '1' ? attendance : <AttendanceRecord>[]),
        ]);
    for (final w in [320.0, 430.0]) {
      tester.view.physicalSize = Size(w, 1133);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'overflow at ${w}px');
    }
  });

  testWidgets('mentor_reports carries over an active placement from an earlier term', (tester) async {
    // Started in August ("Summer Term 2026") and still running in October.
    final laila = _p('9', 'Laila Samir', 'Delta Labs', 88, DateTime(2026, 8, 10), gender: 'female');
    final lailaReports = <MentorReportEntry>[
      // Older week still pending, latest week already approved: the pending
      // one must get its own actionable card.
      MentorReportEntry(report: _report('l1', laila, DateTime(2026, 10, 13), 7, 'Pending'), placement: laila),
      MentorReportEntry(
        report: _report('l2', laila, DateTime(2026, 10, 20), 8, 'Accepted', reviewedAt: DateTime(2026, 10, 22)),
        placement: laila,
      ),
    ];
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorReportsScreen(),
        name: 'mentor_reports_carryover',
        navTabs: mentorTabs,
        navIndex: 4,
        overrides: [
          ...overrides,
          clock,
          mentorPlacementsProvider.overrideWith((ref) async => [laila]),
          mentorReportEntriesProvider.overrideWith((ref) async => lailaReports),
          mentorTaskEntriesProvider.overrideWith((ref) async => <MentorTaskEntry>[]),
          placementAttendanceProvider.overrideWith((ref, id) async => <AttendanceRecord>[]),
        ]);

    expect(find.text('Semester 1 - Fall 2026'), findsOneWidget);
    expect(find.textContaining('No students are placed'), findsNothing);
    expect(find.text('Pending Signature'), findsOneWidget);
    expect(find.text('Approved'), findsNothing);
  });

  testWidgets('mentor_reports empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorReportsScreen(),
        name: 'mentor_reports_empty',
        height: 1133,
        navTabs: mentorTabs,
        navIndex: 4,
        overrides: [
          ...overrides,
          clock,
          mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
          mentorReportEntriesProvider.overrideWith((ref) async => <MentorReportEntry>[]),
          mentorTaskEntriesProvider.overrideWith((ref) async => <MentorTaskEntry>[]),
        ]);
  });
}

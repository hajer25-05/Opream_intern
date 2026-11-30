import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/placements/domain/entities/student_ref.dart';
import 'package:opream/features/reports/domain/entities/daily_report.dart';
import 'package:opream/features/reports/domain/entities/mentor_report_entry.dart';
import 'package:opream/features/notifications/domain/entities/app_notification.dart';
import 'package:opream/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:opream/features/home/presentation/screens/mentor_home_screen.dart';
import 'package:opream/features/placements/presentation/providers/placements_providers.dart';
import 'package:opream/features/reports/presentation/providers/reports_providers.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

Placement _placement(String id, String name, String dept, double attendance) => Placement(
  id: id,
  student: StudentRef(id: 's$id', name: name, department: dept),
  status: 'active',
  attendanceRate: attendance,
);

// Pinned clock so relative times ("2 hours ago") are stable.
final _now = DateTime(2026, 4, 15, 14);
DateTime _clock() => _now;

final _placements = [
  _placement('p1', 'Ahmed Mohamed', 'Computer Science', 75),
  _placement('p2', 'Sara Ali', 'AI & Data Science', 50),
  _placement('p3', 'Omar Mohamed', 'Computer Engineering', 30),
];

void main() {
  testWidgets('mentor_home matches design', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    final now = _now;
    await renderScreen(
      tester,
      const MentorHomeScreen(now: _clock),
      name: 'mentor_home',
      height: 844,
      navTabs: mentorTabs,
      navIndex: 0,
      overrides: [
        ...overrides,
        mentorPlacementsProvider.overrideWith((ref) async => _placements),
        notificationsProvider.overrideWith(
          (ref) async => [
            AppNotification(
              id: 'n1',
              title: 'Ahmed Mohamed submitted his weekly report',
              type: 'report_submitted',
              read: true,
              createdAt: now.subtract(const Duration(hours: 2, minutes: 5)),
            ),
            AppNotification(
              id: 'n2',
              title: 'Sara Ali completed the assessment',
              type: 'assessment_submitted',
              read: true,
              createdAt: now.subtract(const Duration(hours: 5, minutes: 5)),
            ),
          ],
        ),
        mentorReportEntriesProvider.overrideWith((ref) async => <MentorReportEntry>[]),
      ],
    );

    // Tap targets: bell and both "See all" links are at least 42 px tall.
    final bell = tester.getSize(find.bySemanticsLabel('Notifications'));
    expect(bell.width, greaterThanOrEqualTo(48));
    expect(bell.height, greaterThanOrEqualTo(48));
    for (final label in ['See all assigned students', 'See all recent activity']) {
      final size = tester.getSize(find.bySemanticsLabel(label));
      expect(size.height, greaterThanOrEqualTo(42), reason: label);
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
    }

    // Exact Figma geometry (no status bar in the render: y = Figma y - 47).
    expect(tester.getTopLeft(find.text('Hello, Dr.Ahmed')).dy, closeTo(26, 0.5));
    expect(tester.getTopLeft(find.text('Assigned Students')), offsetMoreOrLessEquals(const Offset(21, 311), epsilon: 0.6));
    expect(tester.getTopLeft(find.text('Recent Activity')), offsetMoreOrLessEquals(const Offset(17, 580), epsilon: 0.6));
    expect(tester.getTopRight(find.text('See all').first).dx, closeTo(366, 1));

    // Whole-pixel rhythm, so 1 px strokes and 2 px bars stay crisp.
    double cardTop(String text) =>
        tester.getTopLeft(find.ancestor(of: find.text(text), matching: find.byType(Material)).first).dy;
    expect(cardTop('Search students…'), 81);
    expect(cardTop('Ahmed Mohamed'), 345);
    expect(cardTop('Sara Ali'), 422);
    expect(cardTop('Omar Mohamed'), 499);
    const activity1 = 'Ahmed Mohamed submitted his weekly report';
    const activity2 = 'Sara Ali completed the assessment';
    expect(cardTop(activity1), 609);
    expect(tester.getTopLeft(find.byType(Divider)).dy, 659);
    // Activity rows at the Figma offsets (card top 609).
    expect(tester.getTopLeft(find.text(activity1)).dy, 611);
    expect(tester.getTopLeft(find.text('2 hours ago')).dy, closeTo(641, 0.5));
    expect(tester.getTopLeft(find.text(activity2)).dy, 665);
    expect(tester.getTopLeft(find.text('5 hours ago')).dy, closeTo(686, 0.5));
    expect(tester.getBottomLeft(find.text('5 hours ago')).dy, closeTo(698, 0.5)); // 14 above card bottom 712
    // Badges: 18 px pills at card-relative top 26 and 75.
    double pillTop(Finder text) => tester.getTopLeft(find.ancestor(of: text, matching: find.byType(Container)).first).dy;
    expect(pillTop(find.text('submitted').first), 635);
    expect(pillTop(find.text('submitted').last), 684);
    // The activity 2 title stays on one line next to its badge.
    expect(tester.getSize(find.text('Sara Ali completed the assessment')).height, lessThan(20));
    expect(find.text('2 hours ago'), findsOneWidget);
    expect(find.text('5 hours ago'), findsOneWidget);
  });

  testWidgets('mentor_home narrow width with long titles and reports', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    final now = _now;
    final threeDaysAgo = DateTime(now.year, now.month, now.day - 3, 12);
    const longTitle = 'Ahmed Mohamed submitted his weekly report for the backend track';
    await renderScreen(
      tester,
      const Center(child: SizedBox(width: 320, child: MentorHomeScreen(now: _clock))),
      name: 'mentor_home_narrow',
      height: 844,
      navTabs: mentorTabs,
      navIndex: 0,
      overrides: [
        ...overrides,
        mentorPlacementsProvider.overrideWith((ref) async => _placements),
        notificationsProvider.overrideWith(
          (ref) async => [
            AppNotification(
              id: 'n1',
              title: longTitle,
              type: 'report_submitted',
              read: true,
              createdAt: now.subtract(const Duration(hours: 1)),
            ),
            // Covered by the report below (same student, same day) -> the
            // report row must not be shown twice.
            AppNotification(
              id: 'n2',
              title: 'New daily report from Omar Mohamed',
              type: 'report_submitted',
              read: true,
              createdAt: threeDaysAgo,
            ),
          ],
        ),
        mentorReportEntriesProvider.overrideWith(
          (ref) async => [
            MentorReportEntry(
              placement: _placements[1],
              report: DailyReport(
                id: 'r1',
                student: StudentRef(id: '', name: 'Student'),
                date: DateTime(now.year, now.month, now.day),
                status: 'Rejected',
                submittedAt: now.subtract(const Duration(minutes: 30)),
              ),
            ),
            MentorReportEntry(
              placement: _placements[2],
              report: DailyReport(
                id: 'r2',
                student: StudentRef(id: '', name: 'Student'),
                date: threeDaysAgo.add(const Duration(minutes: 1)),
                status: 'Pending',
              ),
            ),
          ],
        ),
      ],
    );

    // Report row: placement's student name, status-aware title, real time.
    expect(find.text("Sara Ali's daily report was returned"), findsOneWidget);
    expect(find.text('30 min ago'), findsOneWidget);
    // Duplicate of notification n2 is dropped.
    expect(find.text('Omar Mohamed submitted a daily report'), findsNothing);
    expect(find.text('New daily report from Omar Mohamed'), findsOneWidget);

    // The title never runs under its status pill.
    final title = tester.getRect(find.text(longTitle));
    final pill = tester.getRect(find.text('submitted').first);
    expect(title.right, lessThanOrEqualTo(pill.left));
    final returnedTitle = tester.getRect(find.text("Sara Ali's daily report was returned"));
    final returnedPill = tester.getRect(find.text('returned'));
    expect(returnedTitle.right, lessThanOrEqualTo(returnedPill.left));
  });

  testWidgets('mentor_home empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(
      tester,
      const MentorHomeScreen(now: _clock),
      name: 'mentor_home_empty',
      height: 844,
      navTabs: mentorTabs,
      navIndex: 0,
      overrides: [
        ...overrides,
        mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
        notificationsProvider.overrideWith((ref) async => <AppNotification>[]),
        mentorReportEntriesProvider.overrideWith((ref) async => <MentorReportEntry>[]),
      ],
    );
  });
}

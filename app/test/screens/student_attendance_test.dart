import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/features/attendance/data/models/attendance_models.dart';
import 'package:opream/features/attendance/domain/entities/attendance_overview.dart';
import 'package:opream/features/attendance/domain/entities/attendance_record.dart';
import 'package:opream/features/attendance/domain/entities/qr_payload.dart';
import 'package:opream/features/attendance/presentation/providers/student_attendance_providers.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/placements/domain/entities/student_ref.dart';
import 'package:opream/features/sessions/domain/entities/training_session.dart';
import 'package:opream/features/attendance/presentation/screens/attendance_scan_screen.dart';
import 'package:opream/features/attendance/presentation/widgets/student_attendance_common.dart';
import 'package:opream/features/attendance/presentation/screens/student_attendance_screen.dart';

import '../helpers/render.dart';

// "Now" = Sun 29 Nov 2026, 08:50 — ten minutes before today's 09:00 session.
final _now = DateTime(2026, 11, 29, 8, 50);

final _placement = Placement(
  id: 'p1',
  student: StudentRef(id: 's1', name: 'Sama Ahmed'),
  status: 'Active',
  companyName: 'Tech Solutions',
  track: 'Frontend Track',
);

TrainingSession _today({AttendanceRecord? myAttendance}) => TrainingSession(
      id: 'sess-today',
      title: 'Daily Stand-up & Code Lab',
      startTime: DateTime(2026, 11, 29, 9, 0),
      endTime: DateTime(2026, 11, 29, 13, 0),
      status: 'Scheduled',
      location: 'Smart Village Branch · Lab 3',
      trackLabel: 'Frontend Track',
      myAttendance: myAttendance,
    );

final _history = [
  AttendanceRecord(
    id: 'a1',
    status: 'Present',
    sessionId: 's-26',
    sessionTitle: 'React State Management',
    date: DateTime(2026, 11, 26, 9),
    checkInAt: DateTime(2026, 11, 26, 9, 2),
    checkOutAt: DateTime(2026, 11, 26, 13, 0),
  ),
  AttendanceRecord(
    id: 'a2',
    status: 'Late',
    sessionId: 's-25',
    sessionTitle: 'REST APIs & Auth',
    date: DateTime(2026, 11, 25, 9),
    checkInAt: DateTime(2026, 11, 25, 9, 14),
    checkOutAt: DateTime(2026, 11, 25, 13, 0),
  ),
  AttendanceRecord(
    id: 'a3',
    status: 'Absent',
    sessionId: 's-24',
    sessionTitle: 'Git Workflow Workshop',
    date: DateTime(2026, 11, 24, 9),
  ),
];

Future<List<Override>> _overrides({
  required AttendanceOverview overview,
  required List<TrainingSession> today,
  DateTime? now,
}) async =>
    [
      ...await baseOverrides(user: fakeStudent()),
      studentAttendanceClockProvider.overrideWithValue(() => now ?? _now),
      studentActivePlacementProvider.overrideWith((ref) async => _placement),
      studentAttendanceOverviewProvider('p1').overrideWith((ref) async => overview),
      studentTodaySessionsProvider('p1').overrideWith((ref) async => today),
    ];

void main() {
  testWidgets('student attendance — summary, today, history', (tester) async {
    final overview =
        AttendanceOverview(records: _history, present: 15, late: 3, absent: 3, excused: 1, rate: 18 * 100 / 21);
    await renderScreen(tester, const StudentAttendanceScreen(),
        name: 'student_attendance', height: 1060, overrides: await _overrides(overview: overview, today: [_today()]));
    expect(find.text('86%'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);
    expect(find.text("Can't attend? Submit excuse"), findsOneWidget);
  });

  testWidgets('student attendance — checked in, at risk', (tester) async {
    final overview =
        AttendanceOverview(records: _history, present: 9, late: 2, absent: 5, excused: 1, rate: 11 * 100 / 16);
    final session = _today(
      myAttendance: attendanceRecordFromJson({'status': 'Present', 'checkInAt': DateTime(2026, 11, 29, 9, 2).toIso8601String()}),
    );
    await renderScreen(tester, const StudentAttendanceScreen(),
        name: 'student_attendance_checked_in',
        height: 1100,
        overrides: await _overrides(overview: overview, today: [session], now: DateTime(2026, 11, 29, 9, 40)));
    expect(find.text('At risk'), findsOneWidget);
    expect(find.text('Check out'), findsOneWidget);
  });

  testWidgets('student attendance — no active placement', (tester) async {
    await renderScreen(tester, const StudentAttendanceScreen(), name: 'student_attendance_empty', overrides: [
      ...await baseOverrides(user: fakeStudent()),
      studentActivePlacementProvider.overrideWith((ref) async => null),
    ]);
    expect(find.text('Attendance opens once your internship starts.'), findsOneWidget);
  });

  testWidgets('attendance scan — chrome with placeholder camera', (tester) async {
    await renderScreen(
      tester,
      AttendanceScanScreen(
        sessionId: 'sess-today',
        scannerBuilder: (context, onCode) => const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2A3038), Color(0xFF15191E)],
            ),
          ),
        ),
      ),
      name: 'attendance_scan',
      overrides: await baseOverrides(user: fakeStudent()),
    );
    expect(find.text('Scan the QR code shown by your mentor'), findsOneWidget);
    expect(find.text('Enter code manually'), findsOneWidget);
  });

  testWidgets('attendance scan — location sheet after a scan', (tester) async {
    void Function(String)? scan;
    await renderScreen(
      tester,
      AttendanceScanScreen(
        sessionId: 'sess-today',
        scannerBuilder: (context, onCode) {
          scan = onCode;
          return const ColoredBox(color: Color(0xFF1B1F24));
        },
      ),
      name: 'attendance_scan_before_location',
      overrides: [
        ...await baseOverrides(user: fakeStudent()),
        studentActivePlacementProvider.overrideWith((ref) async => null),
      ],
    );
    scan!('{"sessionId":"sess-today","token":"tok"}');
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(find.text('Location needed'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/attendance_scan_location.png'));
  });

  test('QR payload parsing', () {
    expect(QrPayload.parse('abc.def').token, 'abc.def');
    final j = QrPayload.parse('{"sessionId":"s1","token":"tok"}');
    expect(j.sessionId, 's1');
    expect(j.token, 'tok');
    final u = QrPayload.parse('opream://checkin?sessionId=s2&qrToken=t2');
    expect(u.sessionId, 's2');
    expect(u.token, 't2');
  });

  test('overview computes rate from records when no summary', () {
    final o = attendanceOverviewFromJson({
      'attendance': [
        {'status': 'Present'},
        {'status': 'Late'},
        {'status': 'Absent'},
        {'status': 'Excused'},
      ],
    });
    expect(o.present, 1);
    expect(o.late, 1);
    expect(o.absent, 1);
    expect(o.excused, 1);
    expect(o.rate!.round(), 67);
  });

  testWidgets('student attendance — roster says Absent before start: still Check in', (tester) async {
    final overview = AttendanceOverview(records: _history, present: 15, late: 3, absent: 3, excused: 1, rate: 86);
    final session = _today(
      myAttendance: attendanceRecordFromJson({'status': 'Absent'}),
    );
    await renderScreen(tester, const StudentAttendanceScreen(),
        name: 'student_attendance_roster_absent',
        height: 1060,
        overrides: await _overrides(overview: overview, today: [session], now: DateTime(2026, 11, 29, 9, 20)));
    expect(find.text('Check in'), findsOneWidget);
    expect(find.text('Checking in now will be marked Late.'), findsOneWidget);
    expect(find.textContaining('Missed'), findsNothing);
  });

  testWidgets('student attendance — excuse sent, session open: Check in anyway', (tester) async {
    final overview = AttendanceOverview(records: _history, present: 15, late: 3, absent: 3, excused: 1, rate: 86);
    await renderScreen(tester, const StudentAttendanceScreen(),
        name: 'student_attendance_excuse_sent',
        height: 1060,
        overrides: [
          ...await _overrides(overview: overview, today: [_today()]),
          submittedExcusesProvider.overrideWith(() => _FakeExcuses({'sess-today'})),
        ]);
    expect(find.text('Excuse submitted · waiting for mentor'), findsOneWidget);
    expect(find.text('Check in anyway'), findsOneWidget);
  });

  testWidgets('student attendance — excuse rejected after end: server Absent wins', (tester) async {
    final overview = AttendanceOverview(records: _history, present: 15, late: 3, absent: 3, excused: 1, rate: 86);
    final session = _today(
      myAttendance: attendanceRecordFromJson({'status': 'Absent'}),
    );
    await renderScreen(tester, const StudentAttendanceScreen(),
        name: 'student_attendance_missed',
        height: 1060,
        overrides: [
          ...await _overrides(overview: overview, today: [session], now: DateTime(2026, 11, 29, 14, 0)),
          submittedExcusesProvider.overrideWith(() => _FakeExcuses({'sess-today'})),
        ]);
    expect(find.text('Missed — no check-in recorded'), findsOneWidget);
    expect(find.text('Excuse submitted · waiting for mentor'), findsNothing);
  });

  testWidgets('attendance scan — short phone keeps window clear of chrome', (tester) async {
    await renderScreen(
      tester,
      AttendanceScanScreen(
        sessionId: 'sess-today',
        scannerBuilder: (context, onCode) => const ColoredBox(color: Color(0xFF1B1F24)),
      ),
      name: 'attendance_scan_short',
      height: 568,
      overrides: await baseOverrides(user: fakeStudent()),
    );
    final instr = tester.getRect(find.text('The code refreshes every few seconds — hold steady and it scans automatically.'));
    final manual = tester.getRect(find.text('Enter code manually'));
    expect(instr.bottom, lessThan(manual.top - 40));
  });

  test('check-in error classification', () {
    ApiException e(int s, String m, [String? c]) => ApiException(m, statusCode: s, code: c);
    expect(classifyCheckInError(e(422, 'QR token expired')), CheckInError.qrExpired);
    expect(classifyCheckInError(e(422, 'Please check the entered data.')), CheckInError.qrExpired);
    expect(classifyCheckInError(e(422, 'You are outside the branch geofence')), CheckInError.location);
    expect(classifyCheckInError(e(422, 'Check-in is outside the allowed time window')), CheckInError.other);
    expect(classifyCheckInError(e(422, 'Session has not started')), CheckInError.other);
    expect(classifyCheckInError(e(422, 'Rejected', 'OUTSIDE_GEOFENCE')), CheckInError.location);
    expect(classifyCheckInError(e(422, 'Rejected', 'QR_REUSED')), CheckInError.qrExpired);
    expect(classifyCheckInError(e(409, 'dup')), CheckInError.alreadyCheckedIn);
    expect(classifyCheckInError(ApiException('No internet connection.', code: 'NETWORK')), CheckInError.offline);
  });

  test('inactive placements are not active', () {
    Placement p(String s) => Placement(id: 'x', student: StudentRef(id: 's', name: 'n'), status: s);
    expect(placementIsActive(p('Active')), isTrue);
    expect(placementIsActive(p('Inactive')), isFalse);
    expect(placementIsActive(p('Deactivated')), isFalse);
  });
}

class _FakeExcuses extends SubmittedExcuses {
  _FakeExcuses(this.initial);
  final Set<String> initial;
  @override
  Set<String> build() => initial;
}

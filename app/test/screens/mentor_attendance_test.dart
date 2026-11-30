import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/features/attendance/data/models/attendance_models.dart';
import 'package:opream/features/attendance/domain/entities/attendance_roster_entry.dart';
import 'package:opream/features/attendance/presentation/providers/take_attendance_providers.dart';
import 'package:opream/features/sessions/domain/entities/training_session.dart';
import 'package:opream/core/theme/app_theme.dart';
import 'package:opream/features/attendance/presentation/screens/take_attendance_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

// "Now" = Tue 27 Oct 2026, 14:20 — 20 minutes into the 02:00 PM session.
final _now = DateTime(2026, 10, 27, 14, 20);
String _iso(DateTime d) => d.toUtc().toIso8601String();

TrainingSession _session() => TrainingSession(
      id: 's1',
      title: 'Frontend Group C-Weekly',
      startTime: DateTime(2026, 10, 27, 14, 0),
      endTime: DateTime(2026, 10, 27, 14, 45),
      status: 'scheduled',
      trackLabel: 'Frontend',
      location: 'Beni Suef Branch · Lab 3',
    );

Map<String, dynamic> _qr() => {
      'qrToken': 'eyJhbGciOiJIUzI1NiJ9.eyJzaWQiOiJzMSIsIm4iOjQyfQ.Qm9vbV9zaWduZWRfdG9rZW4',
      'expiresAt': _iso(_now.add(const Duration(seconds: 27))),
      'rotatesIn': 30,
    };

List<Map<String, dynamic>> _roster() => [
      {
        'id': 'att1',
        'student': {'id': 'st1', 'firstName': 'Ahmed', 'lastName': 'Mohamed', 'department': 'Computer Science', 'gender': 'male'},
        'status': 'Present',
        'checkInAt': _iso(DateTime(2026, 10, 27, 14, 2)),
      },
      {
        'id': 'att2',
        'student': {'id': 'st2', 'name': 'Sara Ali', 'department': 'AI & Data Science', 'gender': 'female'},
        'status': 'Late',
        'checkInAt': _iso(DateTime(2026, 10, 27, 14, 13)),
      },
      {
        'id': 'att3',
        'student': {'id': 'st3', 'name': 'Omar Mohamed', 'department': 'Computer Engineering', 'gender': 'male'},
        'status': null,
      },
      {
        'id': 'att4',
        'student': {'id': 'st4', 'name': 'Nour Khaled', 'department': 'Software Engineering', 'gender': 'female'},
        'status': 'Absent',
        'excuse': {'status': 'Pending', 'reason': "Medical appointment at 1:30 PM — doctor's note attached."},
      },
    ];

Future<List<Override>> _overrides({
  bool qrError = false,
  Map<String, dynamic>? qr,
  DateTime Function()? clock,
  Future<Map<String, dynamic>> Function()? qrFetch,
}) async {
  // Parsed once so repeated fetches of the same payload return the same object.
  final qrCode = qr == null ? null : sessionQrCodeFromJson(qr);
  return [
    ...await baseOverrides(user: fakeMentor()),
    takeAttendanceClockProvider.overrideWithValue(clock ?? () => _now),
    takeAttendanceSessionProvider.overrideWith((ref, id) async => _session()),
    takeAttendanceQrProvider.overrideWith((ref, id) async {
      if (qrFetch != null) return sessionQrCodeFromJson(await qrFetch());
      if (qrError) {
        throw ApiException('This session is not open for check-in.', statusCode: 422);
      }
      return qrCode ?? sessionQrCodeFromJson(_qr());
    }),
    takeAttendanceRosterProvider.overrideWith((ref, id) async => attendanceRosterFromJson(_roster())),
  ];
}

void main() {
  testWidgets('mentor_attendance QR tab', (tester) async {
    await renderScreen(
      tester,
      const TakeAttendanceScreen(sessionId: 's1'),
      name: 'mentor_attendance',
      height: 1060,
      navTabs: mentorTabs,
      navIndex: 2,
      overrides: [...await _overrides()],
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('0:27'), findsOneWidget);
  });

  testWidgets('mentor_attendance checklist tab', (tester) async {
    await renderScreen(
      tester,
      const TakeAttendanceScreen(sessionId: 's1', initialTab: 1),
      name: 'mentor_attendance_checklist',
      height: 1060,
      navTabs: mentorTabs,
      navIndex: 2,
      overrides: [...await _overrides()],
    );

    // Stage "Mark all present" (Omar only: Nour has a pending excuse).
    await tester.tap(find.text('Mark all present'));
    await tester.pumpAndSettle();
    expect(find.text('Save attendance (1 change)'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mentor_attendance_checklist_staged.png'));
  });

  testWidgets('mentor_attendance QR error', (tester) async {
    await renderScreen(
      tester,
      const TakeAttendanceScreen(sessionId: 's1'),
      name: 'mentor_attendance_qr_error',
      height: 1000,
      navTabs: mentorTabs,
      navIndex: 2,
      overrides: [...await _overrides(qrError: true)],
    );
  });

  group('roster parsing', () {
    test('nested records: student id from student, attendance id from row', () {
      final e = attendanceRosterFromJson(_roster());
      expect(e.map((x) => x.student.id), ['st1', 'st2', 'st3', 'st4']);
      expect(e.map((x) => x.attendanceId), ['att1', 'att2', 'att3', 'att4']);
      expect(e[3].excusePending, isTrue);
    });

    test('flat records: studentId is the student, id is the attendance record', () {
      final e = attendanceRosterFromJson([
        {'id': 'a1', 'sessionId': 's1', 'studentId': 'stu-1', 'status': 'Present'},
        {
          'id': 'a2',
          'sessionId': 's1',
          'studentId': 'stu-2',
          'studentName': 'Sara Ali',
          'status': 'Absent',
          'excuseStatus': 'Pending',
          'excuseReason': 'Sick',
        },
        {'id': 'a3', 'student': null, 'studentId': 'stu-3', 'status': 'Late'},
        {'id': 'a4', 'sessionId': 's1', 'studentId': 'stu-1', 'status': 'Late'}, // duplicate student
      ]);
      expect(e.length, 3);
      expect(e[0].student.id, 'stu-1');
      expect(e[0].attendanceId, 'a1');
      expect(e[0].key, 'stu-1');
      expect(e[0].mark, AttendanceMark.present);
      expect(e[0].canMark, isTrue);
      expect(e[1].student.name, 'Sara Ali');
      expect(e[1].attendanceId, 'a2');
      expect(e[1].excusePending, isTrue);
      expect(e[1].excuseReason, 'Sick');
      expect(e[2].student.id, 'stu-3');
      expect(e[2].attendanceId, 'a3');
      expect(e[2].mark, AttendanceMark.late);
    });

    test('rows without a student id: empty ones dropped, others kept unmarkable, no name de-dup', () {
      final e = attendanceRosterFromJson([
        {},
        {'student': null},
        {'student': {'name': 'No Id'}, 'status': 'Present'},
        {'student': {'name': 'No Id'}, 'status': 'Absent'},
      ]);
      expect(e.length, 2);
      expect(e.every((x) => !x.canMark), isTrue);
      expect(e[0].key, isNot(e[1].key));
      expect(e.every((x) => x.key.isNotEmpty), isTrue);
    });
  });

  group('QR rotation period', () {
    Future<void> pump(WidgetTester tester, Map<String, dynamic> qr) async {
      tester.view.physicalSize = const Size(390, 1060);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final overrides = await _overrides(qr: qr);
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: overrides,
        child: MaterialApp(theme: AppTheme.light(), home: const TakeAttendanceScreen(sessionId: 's1')),
      ));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    testWidgets('a large seconds TTL is not read as milliseconds', (tester) async {
      await pump(tester, {'qrToken': 'tok', 'ttl': 1800});
      expect(find.text('Rotates every 30 min'), findsOneWidget);
      expect(find.textContaining('30:00'), findsOneWidget);
    });

    testWidgets('an explicit ms TTL is honoured and clamped to >= 5 s', (tester) async {
      await pump(tester, {'qrToken': 'tok', 'ttlMs': 1500});
      expect(find.text('Rotates every 5s'), findsOneWidget);
    });

    Future<int Function()> pumpFailing(WidgetTester tester, ApiException error) async {
      var calls = 0;
      var now = _now;
      tester.view.physicalSize = const Size(390, 1060);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final overrides = await _overrides(
        clock: () => now,
        qrFetch: () async {
          calls++;
          if (calls == 1) throw error;
          return {'qrToken': 'tok', 'rotatesIn': 30};
        },
      );
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: overrides,
        child: MaterialApp(theme: AppTheme.light(), home: const TakeAttendanceScreen(sessionId: 's1')),
      ));
      await tester.pump();
      await tester.pump();
      // Advance the screen clock 4 s, one tick at a time.
      for (var i = 0; i < 4; i++) {
        now = now.add(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pump();
      return () => calls;
    }

    testWidgets('transient QR failures retry automatically with backoff', (tester) async {
      final calls = await pumpFailing(tester, ApiException('No internet connection.', code: 'NETWORK'));
      expect(calls(), 2);
      expect(find.text('Live check-in code'), findsOneWidget);
    });

    testWidgets('422 QR failures wait for a manual retry', (tester) async {
      final calls = await pumpFailing(tester, ApiException('Not open.', statusCode: 422));
      expect(calls(), 1);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.textContaining('Retrying automatically'), findsNothing);
    });

    testWidgets('expiresAt only: shows "Expires in", no rotation period', (tester) async {
      await pump(tester, {'qrToken': 'tok', 'expiresAt': _iso(_now.add(const Duration(seconds: 27)))});
      expect(find.textContaining('Rotates every'), findsNothing);
      expect(find.textContaining('Expires in'), findsOneWidget);
    });
  });
}

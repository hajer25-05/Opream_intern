import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../attendance/di/attendance_di.dart';
import '../../../attendance/domain/entities/session_attendee.dart';
import '../../di/sessions_di.dart';
import '../../domain/entities/date_window.dart';
import '../../domain/entities/training_session.dart';

/// The mentor's sessions in a date window (e.g. the visible week), by start.
final mentorSessionsProvider = FutureProvider.autoDispose
    .family<List<TrainingSession>, DateWindow>((ref, w) async {
      final list = await ref.watch(getSessionsProvider)(from: w.from, to: w.to);
      list.sort(
        (a, b) =>
            (a.startTime ?? DateTime(0)).compareTo(b.startTime ?? DateTime(0)),
      );
      return list;
    });

/// Sessions of one placement.
final placementSessionsProvider = FutureProvider.autoDispose
    .family<List<TrainingSession>, String>(
      (ref, placementId) =>
          ref.watch(getSessionsProvider)(placementId: placementId),
    );

/// Clock used by the sessions screen (overridable so golden tests are
/// deterministic: "Today", "Starts in 35 mins", week strip, upcoming/completed split).
final mentorSessionsClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Attendance list of one session (`GET /api/sessions/:id/attendance`).
final mentorSessionRosterProvider = FutureProvider.autoDispose
    .family<List<SessionAttendee>, String>(
      (ref, id) => ref.watch(getSessionAttendeesProvider)(id),
    );

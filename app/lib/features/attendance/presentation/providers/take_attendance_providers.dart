import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../placements/presentation/providers/placements_providers.dart';
import '../../../sessions/di/sessions_di.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../di/attendance_di.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import '../../domain/entities/session_qr_code.dart';

// Providers of the mentor "Take attendance" screen (public so golden tests
// can override them).

/// Clock used for the QR countdown and the session status pill.
final takeAttendanceClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The session being taken, looked up from `GET /api/sessions` (first
/// unfiltered, then a ±60-day window). Null when it can't be found — the
/// screen still works with just the id.
final takeAttendanceSessionProvider = FutureProvider.autoDispose
    .family<TrainingSession?, String>((ref, id) async {
      final getSessions = ref.watch(getSessionsProvider);
      TrainingSession? find(List<TrainingSession> list) {
        for (final s in list) {
          if (s.id == id) return s;
        }
        return null;
      }

      try {
        final s = find(await getSessions());
        if (s != null) return s;
      } catch (_) {}
      final now = ref.read(takeAttendanceClockProvider)();
      try {
        return find(
          await getSessions(
            from: now.subtract(const Duration(days: 60)),
            to: now.add(const Duration(days: 60)),
          ),
        );
      } catch (_) {
        return null;
      }
    });

/// The session's current check-in code. Invalidate to rotate the token.
final takeAttendanceQrProvider = FutureProvider.autoDispose
    .family<SessionQrCode, String>(
      (ref, id) => ref.watch(getSessionQrProvider)(id),
    );

/// The session's roster as returned by `GET /api/sessions/:id/attendance`.
final takeAttendanceRosterProvider = FutureProvider.autoDispose
    .family<List<AttendanceRosterEntry>, String>(
      (ref, id) => ref.watch(getSessionRosterProvider)(id),
    );

/// The roster with fallbacks: session attendees, then the placement's
/// student when the roster endpoint returns nothing.
final takeAttendanceEntriesProvider = FutureProvider.autoDispose
    .family<List<AttendanceRosterEntry>, String>((ref, id) async {
      final entries = await ref.watch(takeAttendanceRosterProvider(id).future);
      if (entries.isNotEmpty) return entries;
      final seen = <String>{};

      TrainingSession? session;
      try {
        session = await ref.watch(takeAttendanceSessionProvider(id).future);
      } catch (_) {}
      if (session != null && session.attendees.isNotEmpty) {
        return [
          for (final (i, s) in session.attendees.indexed)
            if (s.id.isEmpty || seen.add(s.id))
              AttendanceRosterEntry.fromStudent(
                s,
                key: s.id.isEmpty ? '_row$i' : null,
              ),
        ];
      }
      final pid = session?.placementId;
      if (pid != null) {
        try {
          final placements = await ref.watch(mentorPlacementsProvider.future);
          return [
            for (final p in placements)
              if (p.id == pid)
                AttendanceRosterEntry.fromStudent(
                  p.student,
                  gender: p.studentGender,
                  key: '_placement${p.id}',
                ),
          ];
        } catch (_) {}
      }
      return const [];
    });

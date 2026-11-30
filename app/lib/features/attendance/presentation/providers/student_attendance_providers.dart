import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../placements/di/placements_di.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../sessions/di/sessions_di.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../di/attendance_di.dart';
import '../../domain/entities/attendance_overview.dart';

/// Clock for window logic ("Starts in", "ended"); overridden in golden tests.
final studentAttendanceClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// `Placement.isActive` matches on `contains('active')`, which also accepts
/// "Inactive"/"Deactivated" — exclude those here (the entity is shared).
bool placementIsActive(Placement p) {
  final s = p.status.toLowerCase();
  if (s.contains('inactive') ||
      s.contains('deactiv') ||
      s.contains('not active')) {
    return false;
  }
  return p.isActive;
}

/// The student's first active placement, or null when training hasn't started.
final studentActivePlacementProvider = FutureProvider.autoDispose<Placement?>((
  ref,
) async {
  final list = await ref.watch(getMyPlacementsProvider)();
  for (final p in list) {
    if (placementIsActive(p)) return p;
  }
  return null;
});

final studentAttendanceOverviewProvider = FutureProvider.autoDispose
    .family<AttendanceOverview, String>(
      (ref, placementId) =>
          ref.watch(getAttendanceOverviewProvider)(placementId),
    );

/// Today's sessions (from = local midnight, to = next midnight).
final studentTodaySessionsProvider = FutureProvider.autoDispose
    .family<List<TrainingSession>, String>((ref, placementId) async {
      final now = ref.watch(studentAttendanceClockProvider)();
      final from = DateTime(now.year, now.month, now.day);
      final list = await ref.watch(getSessionsProvider)(
        placementId: placementId,
        from: from,
        to: from.add(const Duration(days: 1)),
      );
      list.sort((a, b) => (a.startTime ?? from).compareTo(b.startTime ?? from));
      return list;
    });

/// Sessions the student submitted an excuse for on this device (no GET for
/// "my excuses" exists, so the pending state is remembered locally).
class SubmittedExcuses extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.read(getSubmittedExcusesProvider)();

  void add(String sessionId) {
    state = {...state, sessionId};
    ref.read(saveSubmittedExcusesProvider)(state);
  }

  /// Drops the local flag once the server has decided the session's status.
  void remove(String sessionId) {
    if (!state.contains(sessionId)) return;
    state = {...state}..remove(sessionId);
    ref.read(saveSubmittedExcusesProvider)(state);
  }
}

final submittedExcusesProvider =
    NotifierProvider<SubmittedExcuses, Set<String>>(SubmittedExcuses.new);

/// Invalidates everything the attendance screen shows.
void invalidateStudentAttendance(WidgetRef ref) {
  ref.invalidate(studentActivePlacementProvider);
  ref.invalidate(studentAttendanceOverviewProvider);
  ref.invalidate(studentTodaySessionsProvider);
}

/// A random 128-bit hex id generated once and persisted locally.
String deviceIdFor(WidgetRef ref) => ref.read(getDeviceIdProvider)();

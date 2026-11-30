import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../placements/di/placements_di.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../sessions/di/sessions_di.dart';
import '../../../sessions/domain/entities/training_session.dart';

/// The student's current ACTIVE placement (null when none). Drives the
/// "Today's training" entry point, which is not part of the Figma frame.
final studentHomeActivePlacementProvider =
    FutureProvider.autoDispose<Placement?>((ref) async {
      final list = await ref.watch(getMyPlacementsProvider)();
      for (final p in list) {
        if (studentHomeIsActivePlacement(p.status)) return p;
      }
      return null;
    });

/// Stricter than `Placement.isActive` (which matches any status containing
/// "active"): `INACTIVE` / `DEACTIVATED` / `NOT_ACTIVE` must not count.
@visibleForTesting
bool studentHomeIsActivePlacement(String status) {
  final s = status.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  if (s.isEmpty) return false;
  if (s.contains('inactive') ||
      s.contains('deactivat') ||
      s.contains('notactive'))
    return false;
  return s.contains('active') ||
      s.contains('approved') ||
      s.contains('ongoing') ||
      s.contains('inprogress');
}

/// Sessions of one calendar day (`day` = local midnight):
/// `GET /api/sessions?from=day&to=day+1`.
final studentHomeDaySessionsProvider = FutureProvider.autoDispose
    .family<List<TrainingSession>, DateTime>((ref, day) {
      return ref.watch(getSessionsProvider)(
        from: day,
        to: DateTime(day.year, day.month, day.day + 1),
      );
    });

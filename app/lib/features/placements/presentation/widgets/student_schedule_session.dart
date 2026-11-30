import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/feedback.dart';
import '../../../sessions/di/sessions_di.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../../sessions/presentation/providers/sessions_providers.dart';
import '../../domain/entities/placement.dart';

/// Pick a date + time and create a 30-minute 1:1 session with the student.
Future<void> scheduleStudentSession(
  BuildContext context,
  WidgetRef ref,
  Placement p, {
  required DateTime Function() now,
}) async {
  final name = p.student.name;
  final current = now();
  final date = await showDatePicker(
    context: context,
    initialDate: current,
    firstDate: DateTime(current.year, current.month, current.day),
    lastDate: current.add(const Duration(days: 365)),
    helpText: '1:1 with $name',
  );
  if (date == null || !context.mounted) return;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(current.add(const Duration(hours: 1))),
  );
  if (time == null || !context.mounted) return;
  final start = DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  if (!start.isAfter(now())) {
    showMessage(context, 'Pick a future time', error: true);
    return;
  }
  final end = start.add(const Duration(minutes: 30));

  // Reuse branch / geofence values from this student's latest session (same
  // logic as the mentor sessions screen), falling back to the placement.
  final sessions = [...?ref.read(placementSessionsProvider(p.id)).value]
    ..sort(
      (a, b) =>
          (b.startTime ?? DateTime(0)).compareTo(a.startTime ?? DateTime(0)),
    );
  final latest = sessions.isEmpty
      ? const SessionGeofence()
      : sessions.first.geofence;
  final geofence = SessionGeofence(
    branchId: latest.branchId ?? p.branchId,
    latitude: latest.latitude,
    longitude: latest.longitude,
    radius: latest.radius,
  );

  final ok = await runAction(
    context,
    () => ref.read(createSessionProvider)(
      placementId: p.id,
      title: '1:1 with $name',
      start: start,
      end: end,
      geofence: geofence,
    ),
    success: '1:1 with $name scheduled',
  );
  if (ok) {
    ref.invalidate(placementSessionsProvider(p.id));
    ref.invalidate(mentorSessionsProvider);
  }
}

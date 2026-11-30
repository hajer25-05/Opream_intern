import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../di/sessions_di.dart';
import '../../domain/entities/training_session.dart';
import '../providers/sessions_providers.dart';
import '../utils/session_time.dart';
import 'agenda_sheet.dart';
import 'availability_sheet.dart';
import 'meeting_link_dialog.dart';
import 'session_details_sheet.dart';

/// Action handlers of the mentor sessions screen (reschedule, notes, cancel,
/// agenda / details / availability sheets). Reads live screen state through
/// getters so it never holds stale values.
class SessionActions {
  SessionActions({
    required this.ref,
    required DateTime Function() now,
    required DateTime Function() selected,
    required BuildContext Function() context,
    required bool Function() isMounted,
  }) : _now = now,
       _selected = selected,
       _ctx = context,
       _isMounted = isMounted;

  final WidgetRef ref;
  final DateTime Function() _now;
  final DateTime Function() _selected;
  final BuildContext Function() _ctx;
  final bool Function() _isMounted;

  void _refresh() => ref.invalidate(mentorSessionsProvider);

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final now = _now();
    final first = initial.isBefore(now) ? msDay(initial) : msDay(now);
    final d = await showDatePicker(
      context: _ctx(),
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (d == null || !_isMounted()) return null;
    final t = await showTimePicker(
      context: _ctx(),
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> reschedule(TrainingSession s) async {
    final start = s.startTime ?? _now();
    final duration = (s.endTime != null && s.startTime != null)
        ? s.endTime!.difference(s.startTime!)
        : const Duration(hours: 1);
    final picked = await _pickDateTime(start);
    if (picked == null || !_isMounted()) return;
    final ok = await runAction(
      _ctx(),
      () => ref.read(updateSessionProvider)(
        s.id,
        start: picked,
        end: picked.add(duration),
      ),
      success:
          'Session rescheduled to ${msDayLabel(picked, _now())} ${Fmt.time(picked)}',
    );
    if (ok) _refresh();
  }

  Future<void> addNotes(TrainingSession s) async {
    final text = await promptText(
      _ctx(),
      title: 'Session notes',
      hint: 'Agenda, discussion focus or follow-ups…',
      confirm: 'Save',
      initial: s.description ?? '',
      maxLines: 6,
    );
    if (text == null || !_isMounted()) return;
    final ok = await runAction(
      _ctx(),
      () => ref.read(updateSessionProvider)(s.id, description: text),
      success: 'Notes saved',
    );
    if (ok) _refresh();
  }

  Future<void> cancelSession(TrainingSession s) async {
    final reason = await promptText(
      _ctx(),
      title: 'Cancel session',
      hint: 'Reason (shared with the students)',
      confirm: 'Cancel session',
    );
    if (reason == null || !_isMounted()) return;
    final ok = await runAction(
      _ctx(),
      () => ref.read(cancelSessionProvider)(s.id, reason),
      success: 'Session cancelled',
    );
    if (ok) _refresh();
  }

  /// Dedicated attendance screen (QR check-in + roster marking).
  void takeAttendance(TrainingSession s) =>
      _ctx().push(Routes.mentorSessionAttendance(s.id));

  Future<void> joinCall(TrainingSession s) async {
    final url = s.meetingUrl;
    if (url != null && url.isNotEmpty) {
      await showDialog<void>(
        context: _ctx(),
        builder: (ctx) => MeetingLinkDialog(title: s.title, url: url),
      );
      return;
    }
    // In-person (geofenced) session without a meeting link: the attendance
    // screen shows the check-in QR for the students.
    takeAttendance(s);
  }

  void openAgenda(TrainingSession s) {
    showModalBottomSheet<void>(
      context: _ctx(),
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => AgendaSheet(
        session: s,
        now: _now(),
        onEdit: () {
          Navigator.pop(ctx);
          addNotes(s);
        },
      ),
    );
  }

  void openDetails(TrainingSession s) {
    showModalBottomSheet<void>(
      context: _ctx(),
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SessionDetailsSheet(
        session: s,
        now: _now(),
        onAttendance: () {
          Navigator.pop(ctx);
          takeAttendance(s);
        },
        onReschedule: () {
          Navigator.pop(ctx);
          reschedule(s);
        },
        onAddNotes: () {
          Navigator.pop(ctx);
          addNotes(s);
        },
        onCancel: () {
          Navigator.pop(ctx);
          cancelSession(s);
        },
      ),
    );
  }

  void openAvailability(List<TrainingSession> week) {
    final placements =
        ref.read(mentorPlacementsProvider).value ?? const <Placement>[];
    // Reuse branch / geofence values from an existing session when we have one.
    final geofence = week.isEmpty
        ? const SessionGeofence()
        : week.first.geofence;
    final now = _now();
    final selected = _selected();
    var initial = selected.isBefore(msDay(now)) ? msDay(now) : selected;
    initial = DateTime(initial.year, initial.month, initial.day, 10);
    showModalBottomSheet<void>(
      context: _ctx(),
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => AvailabilitySheet(
        initialStart: initial,
        firstDate: msDay(now),
        placements: placements,
        onSubmit: (start, end, placementId) async {
          final ok = await runAction(
            _ctx(),
            () => ref.read(createSessionProvider)(
              title: 'Office Hours',
              type: 'office_hours',
              start: start,
              end: end,
              placementId: placementId,
              geofence: geofence,
            ),
            success: 'Office hours published',
          );
          if (ok) {
            _refresh();
            if (ctx.mounted) Navigator.pop(ctx);
          }
        },
      ),
    );
  }
}

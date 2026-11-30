// Checklist staging for the mentor "take attendance" screen: locally staged
// manual marks, saved one by one with a mandatory (audited) reason, plus
// Accept / Reject for pending excuses.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../di/attendance_di.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import '../widgets/take_attendance_status_sheet.dart';
import '../widgets/take_attendance_tokens.dart';
import 'take_attendance_providers.dart';

mixin TakeAttendanceChecklistState<W extends ConsumerStatefulWidget>
    on ConsumerState<W> {
  String get sessionId;

  final Map<String, AttendanceMark> staged = {};

  // Marks saved successfully, shown until the refetched roster arrives.
  final Map<String, AttendanceMark> saved = {};
  final Map<String, String> rowErrors = {};
  final Set<String> deciding = {};
  bool saving = false;
  int saveDone = 0;
  int saveTotal = 0;

  AttendanceMark effective(AttendanceRosterEntry e) =>
      staged[e.key] ?? saved[e.key] ?? e.mark;

  void _stage(AttendanceRosterEntry e, AttendanceMark m) {
    if (!e.canMark) return;
    setState(() {
      saved.remove(e.key);
      rowErrors.remove(e.key);
      if (m == e.mark) {
        staged.remove(e.key);
      } else {
        staged[e.key] = m;
      }
    });
  }

  void toggle(AttendanceRosterEntry e, bool checked) {
    if (checked) {
      _stage(e, AttendanceMark.present);
    } else {
      // Unchecking reverts a staged change, or marks an originally-present
      // student absent.
      _stage(
        e,
        e.mark == AttendanceMark.present ? AttendanceMark.absent : e.mark,
      );
    }
  }

  void markAllPresent(List<AttendanceRosterEntry> entries) {
    var changed = 0;
    setState(() {
      for (final e in entries) {
        if (e.excusePending || !e.canMark) continue;
        final m = effective(e);
        if (m == AttendanceMark.none || m == AttendanceMark.absent) {
          rowErrors.remove(e.key);
          saved.remove(e.key);
          if (e.mark == AttendanceMark.present) {
            staged.remove(e.key);
          } else {
            staged[e.key] = AttendanceMark.present;
          }
          changed++;
        }
      }
    });
    if (changed == 0) showMessage(context, 'Everyone is already marked');
  }

  List<(AttendanceRosterEntry, AttendanceMark)> changes(
    List<AttendanceRosterEntry> entries,
  ) => [
    for (final e in entries)
      if (e.canMark && staged[e.key] != null && staged[e.key] != e.mark)
        (e, staged[e.key]!),
  ];

  Future<void> pickStatus(AttendanceRosterEntry e) async {
    final picked = await showModalBottomSheet<AttendanceMark>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => TakeAttendanceStatusSheet(
        name: e.student.name,
        current: effective(e),
        original: e.mark,
      ),
    );
    if (picked != null && mounted) _stage(e, picked);
  }

  Future<void> save(List<AttendanceRosterEntry> entries) async {
    final pending = changes(entries);
    if (pending.isEmpty || saving) return;
    final reason = await promptText(
      context,
      title: 'Reason for manual marks',
      hint: 'Required — saved to the audit log',
      confirm: 'Save',
      initial: 'Marked by mentor in class',
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;

    final manualMark = ref.read(manualMarkProvider);
    setState(() {
      saving = true;
      saveDone = 0;
      saveTotal = pending.length;
      for (final c in pending) {
        rowErrors.remove(c.$1.key);
      }
    });
    var failed = 0;
    for (final (e, m) in pending) {
      try {
        await manualMark(
          sessionId: sessionId,
          studentId: e.student.id,
          status: m.apiValue,
          reason: reason.trim(),
        );
        // Keep showing the new mark (not "Unsaved") until the roster reloads,
        // so the row doesn't flip back to its old status in between.
        if (mounted) {
          setState(() {
            staged.remove(e.key);
            saved[e.key] = m;
          });
        }
      } catch (err) {
        failed++;
        if (mounted) {
          setState(() => rowErrors[e.key] = toAppException(err).message);
        }
      }
      if (mounted) setState(() => saveDone++);
    }
    if (!mounted) return;
    setState(() => saving = false);
    ref.invalidate(takeAttendanceRosterProvider(sessionId));
    unawaited(_clearSavedAfterReload());
    final ok = pending.length - failed;
    if (failed == 0) {
      showMessage(
        context,
        'Attendance saved for $ok student${ok == 1 ? '' : 's'}',
      );
    } else {
      showMessage(
        context,
        'Saved $ok of ${pending.length} — $failed failed. See the highlighted rows.',
        error: true,
      );
    }
  }

  Future<void> _clearSavedAfterReload() async {
    try {
      await ref.read(takeAttendanceEntriesProvider(sessionId).future);
    } catch (_) {
      // Reload failed: keep the optimistic marks until the next refresh.
      return;
    }
    if (mounted) setState(saved.clear);
  }

  Future<void> decideExcuse(AttendanceRosterEntry e, bool accept) async {
    final id = e.attendanceId;
    if (id == null || id.isEmpty) {
      showMessage(
        context,
        'This excuse has no attendance record to decide on.',
        error: true,
      );
      return;
    }
    if (!accept) {
      final ok = await confirmDialog(
        context,
        title: 'Reject excuse?',
        message: '${e.student.name} will stay marked absent for this session.',
        confirm: 'Reject',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    setState(() => deciding.add(id));
    final done = await runAction(
      context,
      () => ref.read(decideExcuseProvider)(id, accept: accept),
      success: accept ? 'Excuse accepted' : 'Excuse rejected',
    );
    if (!mounted) return;
    setState(() => deciding.remove(id));
    if (done) ref.invalidate(takeAttendanceRosterProvider(sessionId));
  }
}

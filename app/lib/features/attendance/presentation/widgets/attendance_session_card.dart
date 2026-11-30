import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../di/attendance_di.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_status.dart';
import '../providers/student_attendance_providers.dart';
import 'attendance_primitives.dart';
import 'student_attendance_common.dart';

enum _Phase {
  checkIn,
  checkOut,
  done,
  markedByMentor,
  excused,
  excuseSent,
  missed,
  cancelled,
}

class AttendanceSessionCard extends ConsumerStatefulWidget {
  const AttendanceSessionCard({
    super.key,
    required this.session,
    required this.record,
    required this.now,
  });

  final TrainingSession session;
  final AttendanceRecord? record;
  final DateTime now;

  @override
  ConsumerState<AttendanceSessionCard> createState() => _SessionCardState();
}

class _SessionCardState extends ConsumerState<AttendanceSessionCard> {
  bool _busy = false;

  TrainingSession get s => widget.session;

  bool get _ended => s.endTime != null && widget.now.isAfter(s.endTime!);

  /// Server state wins over the local "excuse sent" flag. A record that says
  /// Absent (or has no status) before the session ends is NOT treated as a
  /// miss: rosters are often pre-created as Absent, so the student can still
  /// check in and the server decides (409/422).
  _Phase _phase(Set<String> excusesSent) {
    final r = widget.record;
    if (s.isCancelled) return _Phase.cancelled;
    final status = r == null ? AttStatus.pending : attStatusOf(r.status);
    if (r?.checkInAt != null) {
      return r!.checkOutAt == null ? _Phase.checkOut : _Phase.done;
    }
    if (status == AttStatus.excused) return _Phase.excused;
    if (status == AttStatus.present || status == AttStatus.late) {
      return _Phase.markedByMentor;
    }
    final excuseSent = excusesSent.contains(s.id);
    if (_ended) {
      // After the end an Absent record is final (e.g. excuse rejected).
      return excuseSent && status == AttStatus.pending
          ? _Phase.excuseSent
          : _Phase.missed;
    }
    return excuseSent ? _Phase.excuseSent : _Phase.checkIn;
  }

  /// Forget the local excuse flag once the server has a decided status.
  void _pruneExcuseFlag(_Phase phase) {
    if (phase == _Phase.excuseSent || phase == _Phase.checkIn) return;
    if (!ref.read(submittedExcusesProvider).contains(s.id)) return;
    if (phase == _Phase.missed && widget.record == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(submittedExcusesProvider.notifier).remove(s.id);
    });
  }

  Future<void> _checkIn() async {
    await context.push(Routes.attendanceScan(sessionId: s.id));
    if (mounted) invalidateStudentAttendance(ref);
  }

  Future<void> _checkOut() async {
    setState(() => _busy = true);
    try {
      final loc = await acquireLocation();
      final pos = loc.position;
      if (!mounted) return;
      if (pos == null && !sessionIsOnline(s)) {
        showMessage(context, locationIssueText(loc.issue!), error: true);
        return;
      }
      final ok = await runAction(
        context,
        () => ref.read(checkOutProvider)(
          s.id,
          latitude: pos?.latitude,
          longitude: pos?.longitude,
        ),
        success: "You're checked out · ${Fmt.timeShort(DateTime.now())}",
      );
      if (ok && mounted) invalidateStudentAttendance(ref);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _excuse() async {
    final reason = await promptText(
      context,
      title: "Can't attend?",
      hint: 'Tell your mentor why you will miss "${s.title}"',
      confirm: 'Submit excuse',
    );
    if (reason == null || reason.isEmpty || !mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(submitExcuseProvider)(s.id, reason),
      success: 'Excuse sent to your mentor for review.',
    );
    if (ok && mounted) {
      ref.read(submittedExcusesProvider.notifier).add(s.id);
      invalidateStudentAttendance(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    final phase = _phase(ref.watch(submittedExcusesProvider));
    _pruneExcuseFlag(phase);
    final r = widget.record;
    final online = sessionIsOnline(s);
    final track = s.trackLabel ?? s.type;
    return AttBordered(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (track != null && track.isNotEmpty)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: kAttChipBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.groups_rounded,
                          size: 14,
                          color: Color(0xFF131B2E),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            track,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF131B2E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              _timingPill(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            s.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kAttInk,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: kAttPanel,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: kAttPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  Fmt.timeRange(s.startTime, s.endTime),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: kAttInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                online ? Icons.videocam_outlined : Icons.location_on_outlined,
                size: 18,
                color: kAttSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  online
                      ? 'Online session · no GPS needed'
                      : (s.location ?? 'Training location'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: kAttMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._actions(phase, r),
        ],
      ),
    );
  }

  Widget _timingPill() {
    if (s.isCancelled) {
      return const AttPill(label: 'Cancelled', fg: kAttRed, bg: kAttRedBg);
    }
    final now = widget.now;
    final start = s.startTime;
    if (start == null) return const SizedBox.shrink();
    if (now.isBefore(start)) {
      final mins = start.difference(now).inMinutes;
      final label = mins < 60
          ? 'Starts in ${mins < 1 ? 1 : mins} mins'
          : 'Starts at ${Fmt.timeShort(start)}';
      return AttPill(label: label, fg: kAttPrimary, bg: kAttChipBg);
    }
    if (s.endTime == null || now.isBefore(s.endTime!)) {
      return const AttPill(label: 'Live now', fg: kAttGreen, bg: kAttGreenBg);
    }
    return const AttPill(label: 'Ended', fg: kAttMuted, bg: kAttGreyBg);
  }

  List<Widget> _actions(_Phase phase, AttendanceRecord? r) {
    Widget excuseLink() => Center(
      child: TextButton(
        onPressed: _busy ? null : _excuse,
        style: TextButton.styleFrom(foregroundColor: kAttPrimary),
        child: const Text(
          "Can't attend? Submit excuse",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
    switch (phase) {
      case _Phase.checkIn:
        final lateNow =
            s.startTime != null &&
            widget.now.isAfter(s.startTime!.add(kLateAfter));
        return [
          AttPrimaryButton(
            label: 'Check in',
            icon: Icons.qr_code_scanner_rounded,
            onPressed: _checkIn,
          ),
          if (lateNow)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Center(
                child: Text(
                  'Checking in now will be marked Late.',
                  style: TextStyle(
                    fontSize: 12,
                    color: kAttAmber,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          excuseLink(),
        ];
      case _Phase.checkOut:
        return [
          _DoneChip(
            text: 'Checked in ${Fmt.timeShort(r!.checkInAt)}',
            late: attStatusOf(r.status) == AttStatus.late,
          ),
          const SizedBox(height: 12),
          AttPrimaryButton(
            label: 'Check out',
            icon: Icons.logout_rounded,
            busy: _busy,
            onPressed: _checkOut,
          ),
        ];
      case _Phase.done:
        return [
          _DoneChip(
            text:
                'Checked in ${Fmt.timeShort(r!.checkInAt)} · out ${Fmt.timeShort(r.checkOutAt)}',
            late: attStatusOf(r.status) == AttStatus.late,
          ),
        ];
      case _Phase.markedByMentor:
        return [
          _DoneChip(
            text:
                'Marked ${attStatusOf(r!.status) == AttStatus.late ? 'Late' : 'Present'} by your mentor',
            late: attStatusOf(r.status) == AttStatus.late,
          ),
        ];
      case _Phase.excused:
        return [
          const _InfoChip(
            text: 'Excused — no check-in needed',
            fg: kAttPrimary,
            bg: kAttChipBg,
          ),
        ];
      case _Phase.excuseSent:
        return [
          const _InfoChip(
            text: 'Excuse submitted · waiting for mentor',
            fg: kAttPrimary,
            bg: kAttChipBg,
            icon: Icons.hourglass_top_rounded,
          ),
          if (!_ended) ...[
            const SizedBox(height: 4),
            Center(
              child: TextButton.icon(
                onPressed: _busy ? null : _checkIn,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: const Text(
                  'Check in anyway',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: TextButton.styleFrom(foregroundColor: kAttPrimary),
              ),
            ),
          ],
        ];
      case _Phase.missed:
        return [
          const _InfoChip(
            text: 'Missed — no check-in recorded',
            fg: kAttRed,
            bg: kAttRedBg,
            icon: Icons.event_busy_rounded,
          ),
          const SizedBox(height: 4),
          excuseLink(),
        ];
      case _Phase.cancelled:
        return [
          const _InfoChip(
            text: 'This session was cancelled',
            fg: kAttMuted,
            bg: kAttGreyBg,
            icon: Icons.block_rounded,
          ),
        ];
    }
  }
}

class _DoneChip extends StatelessWidget {
  const _DoneChip({required this.text, this.late = false});

  final String text;
  final bool late;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      _InfoChip(
        text: text,
        fg: kAttGreen,
        bg: kAttGreenBg,
        icon: Icons.check_circle_rounded,
      ),
      if (late) const AttPill(label: 'Late', fg: kAttAmber, bg: kAttAmberBg),
    ],
  );
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.text,
    required this.fg,
    required this.bg,
    this.icon = Icons.info_outline_rounded,
  });

  final String text;
  final Color fg;
  final Color bg;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: fg),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../attendance/domain/entities/session_attendee.dart';
import '../../../placements/domain/entities/student_ref.dart';
import '../../domain/entities/training_session.dart';
import '../providers/sessions_providers.dart';
import 'session_buttons.dart';
import 'session_sheet_meta.dart';
import 'session_tokens.dart';

class SessionDetailsSheet extends ConsumerWidget {
  const SessionDetailsSheet({
    super.key,
    required this.session,
    required this.now,
    required this.onAttendance,
    required this.onReschedule,
    required this.onAddNotes,
    required this.onCancel,
  });

  final TrainingSession session;
  final DateTime now;
  final VoidCallback onAttendance;
  final VoidCallback onReschedule;
  final VoidCallback onAddNotes;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(mentorSessionRosterProvider(session.id));
    final desc = session.description ?? '';
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            SessionSheetMeta(session: session, now: now),
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                desc,
                style: msT(14, FontWeight.w400, msInk, height: 20 / 14),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              'ROSTER',
              style: msT(11, FontWeight.w600, msMuted, spacing: 0.55),
            ),
            const SizedBox(height: 4),
            AsyncView<List<SessionAttendee>>(
              value: roster,
              compact: true,
              onRetry: () =>
                  ref.invalidate(mentorSessionRosterProvider(session.id)),
              data: (rows) {
                if (rows.isEmpty && session.attendees.isEmpty) {
                  return const EmptyState(
                    compact: true,
                    message: 'No students on this session yet.',
                  );
                }
                if (rows.isEmpty) {
                  return Column(
                    children: [
                      for (final s in session.attendees)
                        _RosterTile(student: s, status: 'Invited'),
                    ],
                  );
                }
                return Column(
                  children: [
                    for (final r in rows)
                      _RosterTile(student: r.student, status: r.status),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (!session.isCancelled) ...[
              SessionBigButton(
                label: 'Take Attendance',
                icon: const Icon(
                  Icons.fact_check_outlined,
                  size: 16,
                  color: Colors.white,
                ),
                background: msBlue,
                foreground: Colors.white,
                shadow: msBlueShadow(0x40),
                onTap: onAttendance,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.end,
                children: [
                  SessionSmallButton(
                    label: 'Reschedule',
                    icon: const FigmaIcon(
                      '$msA/reschedule_calendar.svg',
                      width: 13.3,
                      height: 13.3,
                    ),
                    background: msGrey2,
                    foreground: msMuted,
                    onTap: onReschedule,
                  ),
                  SessionSmallButton(
                    label: 'Add Notes',
                    icon: const FigmaIcon(
                      '$msA/add_notes.svg',
                      width: 10.7,
                      height: 13.3,
                    ),
                    background: msContainer,
                    foreground: msOnContainer,
                    onTap: onAddNotes,
                  ),
                  SessionSmallButton(
                    label: 'Cancel session',
                    icon: const Icon(
                      Icons.event_busy_outlined,
                      size: 14,
                      color: msDanger,
                    ),
                    background: msAttentionBg,
                    foreground: msDanger,
                    onTap: onCancel,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RosterTile extends StatelessWidget {
  const _RosterTile({required this.student, required this.status});

  final StudentRef student;
  final String status;

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    final good =
        s.contains('present') || s.contains('late') || s.contains('check');
    final bad = s.contains('absent');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          AppAvatar(
            url: student.avatarUrl,
            initials: student.initials,
            size: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name, style: msT(14, FontWeight.w600, msInk)),
                if (student.subtitle.isNotEmpty)
                  Text(
                    student.subtitle,
                    style: msT(12, FontWeight.w400, msMuted),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
            decoration: BoxDecoration(
              color: good
                  ? const Color(0xFFD5F5E6)
                  : (bad ? msAttentionBg : msGrey2),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              status,
              style: msT(
                12,
                FontWeight.w500,
                good ? msGreen : (bad ? msDanger : msMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

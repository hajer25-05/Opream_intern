import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/student_ref.dart';
import '../../domain/entities/training_session.dart';
import '../providers/sessions_providers.dart';
import '../utils/session_time.dart';
import 'session_buttons.dart';
import 'session_tokens.dart';

class FeaturedSessionCard extends ConsumerWidget {
  const FeaturedSessionCard({
    super.key,
    required this.session,
    required this.track,
    required this.onTap,
    required this.onAgenda,
    required this.onJoin,
    required this.onAttendance,
    this.completed = false,
  });

  final TrainingSession session;
  final String? track;
  final VoidCallback onTap;
  final VoidCallback onAgenda;
  final VoidCallback onJoin;
  final VoidCallback onAttendance;
  final bool completed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(mentorSessionRosterProvider(session.id)).value;
    final people = (roster != null && roster.isNotEmpty)
        ? roster.map((r) => r.student).toList()
        : session.attendees;
    final total = (roster != null && roster.isNotEmpty)
        ? roster.length
        : msAttendeeTotal(session);
    final present = roster?.where((r) => r.present).length;
    final names = msJoinNames(people.map((p) => msFirstName(p.name)).toList());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: msShadowMd,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              // Figma has top padding 0 (+2 in the header block); 16 is the
              // spec-recommended normalisation so the chip doesn't touch the edge.
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if ((track ?? '').isNotEmpty) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        height: 18,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: msChipBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const FigmaIcon(
                              '$msA/track_groups.svg',
                              width: 14,
                              height: 7,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                msTrackChipLabel(track!),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: msT(
                                  11,
                                  FontWeight.w500,
                                  msOnChip,
                                  lh: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    session.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: msT(18, FontWeight.w600, msInk, lh: 24.75),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: msGrey3,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const FigmaIcon(
                          '$msA/timer.svg',
                          width: 15,
                          height: 17.5,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            Fmt.timeRange(session.startTime, session.endTime),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: msT(14, FontWeight.w600, msInk, lh: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12 + 7),
                  Text(
                    'ATTENDEES ($total ${total == 1 ? 'STUDENT' : 'STUDENTS'})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: msT(
                      11,
                      FontWeight.w500,
                      msMuted,
                      lh: 14,
                      spacing: 0.55,
                    ),
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 32,
                    child: Row(
                      children: [
                        _AvatarStack(
                          people: people,
                          counter: '${present ?? '–'}/$total',
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            names.isEmpty ? 'No students yet' : names,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: msT(13, FontWeight.w400, msMuted, lh: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12 + 4),
                  Row(
                    children: [
                      Expanded(
                        child: SessionBigButton(
                          label: 'Agenda',
                          icon: const FigmaIcon(
                            '$msA/agenda_doc.svg',
                            width: 12,
                            height: 15,
                          ),
                          background: msGrey2,
                          foreground: msInk,
                          onTap: onAgenda,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SessionBigButton(
                          label: completed ? 'Attendance' : 'Join Call',
                          icon: completed
                              ? const Icon(
                                  Icons.fact_check_outlined,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : const FigmaIcon(
                                  '$msA/join_call_video.svg',
                                  width: 15,
                                  height: 12,
                                ),
                          background: msBlue,
                          foreground: Colors.white,
                          shadow: msBlueShadow(0x40),
                          onTap: completed ? onAttendance : onJoin,
                        ),
                      ),
                    ],
                  ),
                  if (!completed) ...[
                    // Added entry point (not in the frame): the dedicated attendance screen.
                    const SizedBox(height: 8),
                    SessionBigButton(
                      label: 'Take Attendance',
                      icon: const Icon(
                        Icons.fact_check_outlined,
                        size: 16,
                        color: msOnContainer,
                      ),
                      background: msContainer,
                      foreground: msOnContainer,
                      height: 36,
                      onTap: onAttendance,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 32 px avatars overlapping by 8, each with a 2 px white ring, then the counter.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.people, required this.counter});

  final List<StudentRef> people;
  final String counter;

  static const _ring = [BoxShadow(color: Colors.white, spreadRadius: 2)];

  @override
  Widget build(BuildContext context) {
    final shown = people.take(3).toList();
    final counterLeft = 24.0 * shown.length;
    return SizedBox(
      width: counterLeft + 32,
      height: 32,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < shown.length; i++)
            PositionedDirectional(
              start: 24.0 * i,
              top: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: _ring,
                ),
                child: AppAvatar(
                  url: shown[i].avatarUrl,
                  initials: shown[i].initials,
                  size: 32,
                  // Design: two male, one female cartoon avatar.
                  placeholderAsset: i % 3 == 2 ? msFemaleAvatar : msMaleAvatar,
                ),
              ),
            ),
          PositionedDirectional(
            start: counterLeft,
            top: 0,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: msGrey1,
                shape: BoxShape.circle,
                boxShadow: _ring,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  counter,
                  style: msT(11, FontWeight.w600, msInk, lh: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/training_session.dart';
import '../utils/session_time.dart';
import 'session_buttons.dart';
import 'session_item_parts.dart';
import 'session_tokens.dart';

class GroupSessionCard extends StatelessWidget {
  const GroupSessionCard({
    super.key,
    required this.session,
    required this.now,
    required this.onDetails,
  });

  final TrainingSession session;
  final DateTime now;
  final VoidCallback onDetails;

  Widget get _typeIcon {
    final t = '${session.type ?? ''} ${session.title}'.toLowerCase();
    if (session.isOfficeHours) {
      return const FigmaIcon(
        '$msA/availability_clock.svg',
        width: 20,
        height: 20,
      );
    }
    if (t.contains('code') || t.contains('review') || t.contains('dev')) {
      return const FigmaIcon('$msA/terminal.svg', width: 20, height: 16);
    }
    if (t.contains('design'))
      return const Icon(Icons.palette_outlined, size: 20, color: msBlue);
    return const Icon(Icons.groups_outlined, size: 22, color: msBlue);
  }

  @override
  Widget build(BuildContext context) {
    final n = msAttendeeTotal(session);
    final cohort = session.trackLabel;
    final subtitle = cohort == null || cohort.isEmpty
        ? '$n ${n == 1 ? 'Student' : 'Students'}'
        : '$cohort ($n ${n == 1 ? 'Student' : 'Students'})';
    final dayLabel = msDayLabel(session.startTime, now);
    final soon = dayLabel == 'Today' || dayLabel == 'Tomorrow';
    final desc = session.description ?? '';
    final isReview = session.title.toLowerCase().contains('review');
    final virtual =
        (session.meetingUrl ?? '').isNotEmpty ||
        (session.location ?? '').toLowerCase().contains('virtual') ||
        (session.location ?? '').toLowerCase().contains('online');
    final room = (session.location ?? '').isNotEmpty
        ? session.location!
        : ((session.meetingUrl ?? '').isNotEmpty
              ? 'Online meeting'
              : 'Location TBA');

    return SessionItemCard(
      onTap: onDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SessionItemHeader(
            leading: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: msChipBg,
                shape: BoxShape.circle,
              ),
              child: _typeIcon,
            ),
            title: session.title,
            subtitle: subtitle,
            subtitleLines: 1,
            dayLabel: dayLabel,
            dayColor: soon ? msBlue : msInk,
            time: Fmt.time(session.startTime),
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 12),
            SessionInfoBox(
              icon: isReview
                  ? const FigmaIcon('$msA/code.svg', width: 13.3, height: 8)
                  : const FigmaIcon(
                      '$msA/agenda_doc.svg',
                      width: 9,
                      height: 11.3,
                      color: msGreen,
                    ),
              label: isReview ? 'REVIEW TARGET' : 'AGENDA',
              text: desc,
            ),
          ],
          const SizedBox(height: 12 + 4),
          Row(
            children: [
              virtual
                  ? const FigmaIcon('$msA/videocam.svg', width: 15, height: 12)
                  : const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: msMuted,
                    ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  room,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: msT(13, FontWeight.w400, msMuted, lh: 18),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                // Bounded so the button's label can ellipsize instead of overflowing.
                constraints: const BoxConstraints(maxWidth: 160),
                child: SessionSmallButton(
                  label: 'View Details',
                  icon: const FigmaIcon(
                    '$msA/visibility.svg',
                    width: 14.7,
                    height: 10,
                  ),
                  background: msGrey2,
                  foreground: msBlue,
                  onTap: onDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../domain/entities/training_session.dart';
import '../utils/session_time.dart';
import 'session_buttons.dart';
import 'session_item_parts.dart';
import 'session_tokens.dart';

class OneOnOneCard extends StatelessWidget {
  const OneOnOneCard({
    super.key,
    required this.session,
    required this.placement,
    required this.now,
    required this.onTap,
    required this.onReschedule,
    required this.onAddNotes,
  });

  final TrainingSession session;
  final Placement? placement;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onReschedule;
  final VoidCallback onAddNotes;

  @override
  Widget build(BuildContext context) {
    final student = session.attendees.isNotEmpty
        ? session.attendees.first
        : placement?.student;
    final attention = placement?.atRisk ?? false;
    final dayLabel = msDayLabel(session.startTime, now);
    final soon = dayLabel == 'Today' || dayLabel == 'Tomorrow';
    final notes = session.description ?? '';
    return SessionItemCard(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, c) {
          // Inner width is 326 at 390 px; tighten the button gap below 300 (320 px screens).
          final narrow = c.maxWidth < 300;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SessionItemHeader(
                leading: AppAvatar(
                  url: student?.avatarUrl,
                  initials: student?.initials ?? '',
                  size: 44,
                  placeholderAsset: msMaleAvatar,
                ),
                pill: attention
                    ? Container(
                        height: 18,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: msAttentionBg,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          'Attention Needed',
                          maxLines: 1,
                          softWrap: false,
                          style: msT(11, FontWeight.w500, msDanger, lh: 14),
                        ),
                      )
                    : null,
                title: student?.name ?? session.title,
                subtitle: student == null
                    ? (session.type ?? '1-on-1')
                    : session.title,
                subtitleLines: 2,
                dayLabel: dayLabel,
                dayColor: soon ? msBlue : msInk,
                time: Fmt.time(session.startTime),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 6),
                SessionInfoBox(
                  icon: const FigmaIcon(
                    '$msA/flag.svg',
                    width: 10,
                    height: 11.3,
                  ),
                  label: 'DISCUSSION FOCUS',
                  text: notes,
                ),
              ],
              SizedBox(height: notes.isNotEmpty ? 19 : 12),
              // Wrap: buttons keep their natural width; they only drop to a second
              // line (end-aligned) when even the narrow gap doesn't fit.
              Wrap(
                alignment: WrapAlignment.end,
                spacing: narrow ? 8 : 20,
                runSpacing: 8,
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
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../sessions/domain/entities/training_session.dart';
import 'student_details_tokens.dart';
import 'student_details_helpers.dart';
import 'student_tile_shell.dart';

class StudentSessionTile extends StatelessWidget {
  const StudentSessionTile({super.key, required this.session});

  final TrainingSession session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final now = DetailsClock.of(context);
    final (String label, Color bg, Color fg) = s.isCancelled
        ? ('Cancelled', sdErrorContainer, sdError)
        : isSessionDone(s, now)
        ? ('Completed', const Color(0xFFD6F2E4), sdSuccess)
        : ('Upcoming', sdPrimaryContainer, sdPrimary);
    final when = [
      dayLabel(s.startTime, now),
      Fmt.timeRange(s.startTime, s.endTime),
    ].where((e) => e.isNotEmpty).join(' • ');
    return StudentTileShell(
      icon: const FigmaIcon('$sdAssets/calendar.svg', width: 18.67, height: 20),
      chipLabel: label,
      chipBg: bg,
      chipFg: fg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.title,
            style: sdText(14, FontWeight.w600, sdOnSurface, height: 20 / 14),
          ),
          if (when.isNotEmpty)
            Text(
              when,
              style: sdText(12, FontWeight.w400, sdSecondary, height: 16 / 12),
            ),
          if ((s.location ?? '').isNotEmpty)
            Text(
              s.location!,
              style: sdText(12, FontWeight.w400, sdOutline, height: 16 / 12),
            ),
        ],
      ),
    );
  }
}

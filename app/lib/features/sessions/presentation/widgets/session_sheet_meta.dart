import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../domain/entities/training_session.dart';
import '../utils/session_time.dart';
import 'session_tokens.dart';

class SessionSheetMeta extends StatelessWidget {
  const SessionSheetMeta({super.key, required this.session, required this.now});

  final TrainingSession session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: msBlue),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: msT(13, FontWeight.w500, msMuted))),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(session.title, style: msT(18, FontWeight.w600, msInk)),
        line(
          Icons.event_outlined,
          '${msDayLabel(session.startTime, now)} · ${Fmt.timeRange(session.startTime, session.endTime)}',
        ),
        if ((session.location ?? '').isNotEmpty)
          line(Icons.location_on_outlined, session.location!),
        if ((session.trackLabel ?? '').isNotEmpty)
          line(Icons.groups_outlined, session.trackLabel!),
        if (session.isCancelled) line(Icons.block, 'Cancelled'),
      ],
    );
  }
}

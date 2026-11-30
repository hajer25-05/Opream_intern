import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/async_view.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../domain/entities/training_session.dart';
import '../utils/session_time.dart';
import 'empty_day_card.dart';
import 'featured_session_card.dart';
import 'group_session_card.dart';
import 'one_on_one_card.dart';
import 'session_tokens.dart';
import 'sessions_day_row.dart';

/// Body under the tabs: the selected day's featured card plus the week's list.
class SessionsDayBody extends StatelessWidget {
  const SessionsDayBody({
    super.key,
    required this.list,
    required this.placements,
    required this.now,
    required this.selected,
    required this.tab,
    required this.onDetails,
    required this.onAgenda,
    required this.onJoin,
    required this.onAttendance,
    required this.onReschedule,
    required this.onAddNotes,
    required this.onAvailability,
  });

  final List<TrainingSession> list;
  final List<Placement> placements;
  final DateTime now;
  final DateTime selected;
  final int tab;
  final void Function(TrainingSession) onDetails;
  final void Function(TrainingSession) onAgenda;
  final void Function(TrainingSession) onJoin;
  final void Function(TrainingSession) onAttendance;
  final void Function(TrainingSession) onReschedule;
  final void Function(TrainingSession) onAddNotes;
  final VoidCallback onAvailability;

  @override
  Widget build(BuildContext context) {
    int byStart(TrainingSession a, TrainingSession b) {
      final x = a.startTime, y = b.startTime;
      if (x == null || y == null) return x == null ? (y == null ? 0 : 1) : -1;
      return x.compareTo(y);
    }

    final onDay = list.where((s) => msSameDay(s.startTime, selected)).toList()
      ..sort(byStart);
    // Upcoming / office hours: the next session of the day; completed: the most recent one.
    final featured = onDay.isEmpty
        ? null
        : (tab == 1 ? onDay.last : onDay.first);
    // The whole week stays listed (as designed), with the selected day's other sessions first.
    final rest = list.where((s) => s != featured).toList()
      ..sort((a, b) {
        final da = msSameDay(a.startTime, selected) ? 0 : 1;
        final db = msSameDay(b.startTime, selected) ? 0 : 1;
        return da != db ? da - db : byStart(a, b);
      });
    final isToday = msSameDay(now, selected);
    final dayTitle = isToday ? 'Today' : DateFormat('EEEE').format(selected);
    final sectionTitle = switch (tab) {
      0 => 'Upcoming This Week',
      1 => 'Completed This Week',
      _ => 'Office Hours This Week',
    };
    Placement? placementOf(TrainingSession s) {
      for (final p in placements) {
        if (p.id == s.placementId) return p;
      }
      return null;
    }

    String? pill;
    if (featured != null && tab != 1) {
      final v = msStartsIn(featured, now);
      if (v.isNotEmpty && v != 'Ended') pill = v;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SessionsDayRow(title: dayTitle, pill: pill),
        const SizedBox(height: 11),
        if (featured != null)
          FeaturedSessionCard(
            session: featured,
            track: featured.trackLabel ?? placementOf(featured)?.track,
            onTap: () => onDetails(featured),
            onAgenda: () => onAgenda(featured),
            onJoin: () => onJoin(featured),
            onAttendance: () => onAttendance(featured),
            completed: msIsCompleted(featured, now),
          )
        else
          EmptyDayCard(
            message: switch (tab) {
              0 =>
                isToday
                    ? 'No more sessions today.'
                    : 'No upcoming sessions on $dayTitle.',
              1 => 'No completed sessions on ${isToday ? 'today' : dayTitle}.',
              _ => 'No office hours on ${isToday ? 'today' : dayTitle}.',
            },
            actionLabel: tab == 1 ? null : 'Set availability',
            onAction: () => onAvailability(),
          ),
        const SizedBox(height: 11),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            sectionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: msT(16, FontWeight.w600, msInk, lh: 22),
          ),
        ),
        const SizedBox(height: 14),
        if (rest.isEmpty)
          EmptyState(
            compact: true,
            message: switch (tab) {
              0 => 'Nothing else scheduled this week.',
              1 => 'No other completed sessions this week.',
              _ =>
                'No other office hours this week. Tap Availability to add some.',
            },
          ),
        for (var i = 0; i < rest.length; i++) ...[
          if (i > 0) const SizedBox(height: 11),
          if (msIsOneOnOne(rest[i]))
            OneOnOneCard(
              session: rest[i],
              placement: placementOf(rest[i]),
              now: now,
              onTap: () => onDetails(rest[i]),
              onReschedule: () => onReschedule(rest[i]),
              onAddNotes: () => onAddNotes(rest[i]),
            )
          else
            GroupSessionCard(
              session: rest[i],
              now: now,
              onDetails: () => onDetails(rest[i]),
            ),
        ],
      ],
    );
  }
}

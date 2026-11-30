import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/training_session.dart';
import '../utils/session_time.dart';
import 'session_tokens.dart';

// ---------------------------------------------------------------------------
// Week strip ("Calendar Quick Date Picker Strip")
// ---------------------------------------------------------------------------
class SessionsWeekStrip extends StatelessWidget {
  const SessionsWeekStrip({
    super.key,
    required this.selected,
    required this.today,
    required this.sessions,
    required this.onSelect,
    required this.onSwipe,
  });

  final DateTime selected;
  final DateTime today;
  final List<TrainingSession> sessions;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onSwipe;

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(
      selected.year,
      selected.month,
      selected.day - (selected.weekday - 1),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() < 200) return;
          onSwipe(v < 0 ? 1 : -1);
        },
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: msShadow5,
          ),
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final day = DateTime(
                        monday.year,
                        monday.month,
                        monday.day + i,
                      );
                      final has = sessions.any(
                        (s) => msSameDay(s.startTime, day),
                      );
                      return _DayCell(
                        date: day,
                        selected: day == selected,
                        hasSessions: has,
                        past: day.isBefore(today),
                        onTap: () => onSelect(day),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.hasSessions,
    required this.past,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool hasSessions;
  final bool past;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('EEE').format(date);
    final Widget content;
    if (selected) {
      content = Container(
        height: 64,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: msBlue,
          borderRadius: BorderRadius.circular(8),
          boxShadow: msBlueShadow(0x33),
        ),
        child: Column(
          children: [
            Text(
              label.toUpperCase(),
              maxLines: 1,
              style: msT(11, FontWeight.w600, msContainer, lh: 14),
            ),
            const SizedBox(height: 2),
            Text(
              '${date.day}',
              maxLines: 1,
              style: msT(16, FontWeight.w700, Colors.white, lh: 22),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 6,
              height: 6,
              child: hasSessions
                  ? const DecoratedBox(
                      decoration: BoxDecoration(
                        color: msMint,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      );
    } else {
      final cell = SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Column(
            children: [
              Text(
                label,
                maxLines: 1,
                style: msT(11, FontWeight.w500, msMuted, lh: 14),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                maxLines: 1,
                style: msT(14, FontWeight.w600, msInk, lh: 20),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 4,
                height: 4,
                child: hasSessions
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: past ? msPastDot : msBlue,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      );
      // A day without sessions is rendered at 60% opacity (Figma "Fri").
      content = hasSessions ? cell : Opacity(opacity: 0.6, child: cell);
    }
    return Semantics(
      button: true,
      selected: selected,
      label: DateFormat('EEEE d MMMM').format(date),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      ),
    );
  }
}

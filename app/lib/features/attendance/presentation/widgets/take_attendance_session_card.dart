import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../sessions/domain/entities/training_session.dart';
import 'take_attendance_tokens.dart';

class TakeAttendanceSessionCard extends StatelessWidget {
  const TakeAttendanceSessionCard({
    super.key,
    required this.session,
    required this.now,
  });

  final AsyncValue<TrainingSession?> session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = session.value;
    if (s == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: taCardDecoration(),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (session.isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(Icons.event_note_outlined, size: 20, color: taMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  session.isLoading
                      ? 'Loading session…'
                      : 'Session details unavailable',
                  style: taText(14, FontWeight.w500, taMuted),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final online = isOnlineSession(s);
    final (pill, pillBg, pillFg) = _statusPill(s);
    final day = s.startTime == null
        ? ''
        : DateFormat('EEE, MMM d').format(s.startTime!);
    final time = [
      if (s.startTime != null) DateFormat('hh:mm a').format(s.startTime!),
      if (s.endTime != null) DateFormat('hh:mm a').format(s.endTime!),
    ].join(' – ');
    final track = (s.trackLabel ?? '').trim();
    final place = online
        ? 'Online session · GPS not required'
        : (s.location ?? 'Location not set');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: taCardDecoration(),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (track.isNotEmpty)
                  Flexible(
                    child: Container(
                      height: 20,
                      padding: const EdgeInsetsDirectional.only(
                        start: 6,
                        end: 8,
                      ),
                      decoration: BoxDecoration(
                        color: taChipBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.groups, size: 14, color: taOnChip),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              track.toLowerCase().endsWith('track')
                                  ? track
                                  : '$track Track',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: taText(11, FontWeight.w500, taOnChip),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Spacer(),
                if (pill != null)
                  Container(
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      pill,
                      style: taText(12, FontWeight.w600, pillFg, height: 1.2),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              s.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: taText(18, FontWeight.w600, taInk),
            ),
            if (time.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: taGrey3,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: time,
                              style: taText(14, FontWeight.w600, taInk),
                            ),
                            if (day.isNotEmpty)
                              TextSpan(
                                text: '  ·  $day',
                                style: taText(13, FontWeight.w500, taMuted),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  online ? Icons.videocam_outlined : Icons.location_on_outlined,
                  size: 18,
                  color: taMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: taText(13, FontWeight.w500, taMuted),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  (String?, Color, Color) _statusPill(TrainingSession s) {
    if (s.isCancelled) return ('Cancelled', taAbsentBg, taDanger);
    final start = s.startTime;
    final end = s.endTime;
    if (start == null) return (null, taGrey1, taMuted);
    if (now.isBefore(start)) {
      final m = start.difference(now).inMinutes;
      if (m < 60) {
        return (
          'Starts in ${math.max(1, m)} mins',
          taAbsentBg,
          AppColors.primary,
        );
      }
      return ('Upcoming', taChipBg, taOnContainer);
    }
    if (end == null || now.isBefore(end)) {
      return ('Live now', taPresentBg, taGreen);
    }
    return ('Ended', taGrey1, taMuted);
  }
}

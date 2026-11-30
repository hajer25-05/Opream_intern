import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import 'take_attendance_tokens.dart';

class TakeAttendanceCheckedInCard extends StatelessWidget {
  const TakeAttendanceCheckedInCard({
    super.key,
    required this.roster,
    required this.onRetry,
  });

  final AsyncValue<List<AttendanceRosterEntry>> roster;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final list = roster.value;
    Widget body;
    if (list == null) {
      body = roster.hasError
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    toAppException(roster.error!).message,
                    style: taText(13, FontWeight.w500, taMuted),
                  ),
                ),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            )
          : Text(
              'Loading roster…',
              style: taText(13, FontWeight.w500, taMuted),
            );
    } else {
      final present = list
          .where((e) => e.mark == AttendanceMark.present)
          .length;
      final late = list.where((e) => e.mark == AttendanceMark.late).length;
      final excused = list
          .where((e) => e.mark == AttendanceMark.excused)
          .length;
      final checked = present + late;
      final total = list.length;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$checked',
                style: taText(
                  28,
                  FontWeight.w700,
                  AppColors.primary,
                  height: 1,
                ),
              ),
              Text(
                ' / $total',
                style: taText(20, FontWeight.w600, taInk, height: 1.1),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: Text(
                  'checked in',
                  style: taText(14, FontWeight.w500, taMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : checked / total,
              minHeight: 8,
              backgroundColor: taGrey1,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _Legend(color: taGreen, label: 'Present $present'),
              _Legend(color: taLateDot, label: 'Late $late'),
              if (excused > 0)
                _Legend(color: taMuted, label: 'Excused $excused'),
              _Legend(
                color: taOutline,
                label: 'Not yet ${total - checked - excused}',
              ),
            ],
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: taCardDecoration(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.how_to_reg_outlined, size: 18, color: taMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'ATTENDANCE',
                    style: taText(12, FontWeight.w600, taMuted, spacing: 0.6),
                  ),
                ),
                if (roster.isLoading && list != null)
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 1.6),
                  )
                else
                  Text(
                    'Live · updates every 10s',
                    style: taText(12, FontWeight.w500, taMuted),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: taText(13, FontWeight.w500, taMuted)),
    ],
  );
}

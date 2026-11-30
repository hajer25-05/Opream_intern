import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/format.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_status.dart';
import 'attendance_primitives.dart';
import 'student_attendance_common.dart';

class AttendanceHistoryCard extends StatelessWidget {
  const AttendanceHistoryCard({super.key, required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) => AttBordered(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Column(
      children: [
        for (var i = 0; i < records.length; i++) ...[
          if (i > 0) const Divider(height: 1, thickness: 1, color: kAttGreyBg),
          _HistoryRow(record: records[i]),
        ],
      ],
    ),
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final status = attStatusOf(r.status);
    final String detail;
    if (r.checkInAt != null) {
      detail = r.checkOutAt == null
          ? 'In ${Fmt.timeShort(r.checkInAt)}'
          : '${Fmt.timeShort(r.checkInAt)} – ${Fmt.timeShort(r.checkOutAt)}';
    } else {
      detail = switch (status) {
        AttStatus.excused => 'Excuse accepted',
        AttStatus.absent => 'No check-in',
        AttStatus.present || AttStatus.late => 'Marked by mentor',
        AttStatus.pending => 'Awaiting record',
      };
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 50,
            decoration: BoxDecoration(
              color: kAttPanel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  r.date == null
                      ? ''
                      : DateFormat('MMM').format(r.date!).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: kAttSecondary,
                  ),
                ),
                Text(
                  r.date == null ? '–' : '${r.date!.day}',
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: kAttInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.sessionTitle ?? 'Training session',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kAttInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    if (r.date != null) DateFormat('EEE').format(r.date!),
                    detail,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: kAttMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          attStatusPill(status),
        ],
      ),
    );
  }
}

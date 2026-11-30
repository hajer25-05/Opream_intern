import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../reports/domain/entities/daily_report.dart';
import 'student_details_tokens.dart';
import 'student_tile_shell.dart';

class StudentReportTile extends StatelessWidget {
  const StudentReportTile({super.key, required this.report});

  final DailyReport report;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final (String label, Color bg, Color fg) = r.isApproved
        ? ('Approved', const Color(0xFFD6F2E4), sdSuccess)
        : r.status.toLowerCase().contains('reject')
        ? ('Rejected', sdErrorContainer, sdError)
        : ('Pending', sdPrimaryContainer, sdPrimary);
    final meta = [
      if (r.date != null) Fmt.date(r.date),
      if (r.hoursWorked != null) '${sdNum(r.hoursWorked!)} h',
    ].join(' • ');
    return StudentTileShell(
      icon: const Icon(Icons.description_outlined, size: 20, color: sdPrimary),
      chipLabel: label,
      chipBg: bg,
      chipFg: fg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            meta.isEmpty ? 'Daily report' : meta,
            style: sdText(14, FontWeight.w600, sdOnSurface, height: 20 / 14),
          ),
          if (r.summary.isNotEmpty)
            Text(
              r.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: sdText(12, FontWeight.w400, sdSecondary, height: 16 / 12),
            ),
        ],
      ),
    );
  }
}

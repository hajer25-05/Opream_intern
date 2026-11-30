import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/daily_report.dart';
import 'report_log_parts.dart';
import 'report_view_models.dart';
import 'reports_tokens.dart';

class WeekLogSheet extends StatelessWidget {
  const WeekLogSheet({
    super.key,
    required this.log,
    required this.stateOf,
    required this.onApprove,
    required this.onRequestChanges,
    required this.onProfile,
  });

  final WeekLog log;
  final LogState Function(DailyReport) stateOf;
  final VoidCallback onApprove;
  final VoidCallback onRequestChanges;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final pending = log.state == LogState.pending;
    final hours = log.hours;
    final feedback = log.reports
        .map((r) => r.feedback)
        .whereType<String>()
        .where((f) => f.trim().isNotEmpty)
        .toList();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  ReportStudentAvatar(placement: log.placement, size: 44),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.studentName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: rpText(
                            16,
                            FontWeight.w600,
                            kRpOnSurface,
                            lh: 22,
                          ),
                        ),
                        Text(
                          [
                            log.company,
                            if (hours != null) '${rpNum(hours)} hrs logged',
                          ].where((s) => s.isNotEmpty).join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: rpText(
                            13,
                            FontWeight.w400,
                            kRpOnSurfaceVariant,
                            lh: 18,
                          ),
                        ),
                        // Under the name (not beside it) so long names keep
                        // the full width on narrow phones.
                        const SizedBox(height: 6),
                        LogStatusChip(state: log.state),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: rpText(14, FontWeight.w600, kRpOnSurface, lh: 20),
                  ),
                  Text(
                    '${DateFormat('EEE, MMM d').format(log.weekStart)} – '
                    '${DateFormat('EEE, MMM d').format(log.weekStart.add(const Duration(days: 6)))}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: rpText(
                      12,
                      FontWeight.w400,
                      kRpOnSurfaceVariant,
                      lh: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final r in log.reports)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: kRpSurfaceLow,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.date == null
                                      ? 'Log entry'
                                      : DateFormat(
                                          'EEEE, MMM d',
                                        ).format(r.date!),
                                  style: rpText(
                                    13,
                                    FontWeight.w600,
                                    kRpOnSurface,
                                    lh: 18,
                                  ),
                                ),
                              ),
                              if (r.hoursWorked != null)
                                Text(
                                  '${rpNum(r.hoursWorked!)} hrs',
                                  style: rpText(
                                    11,
                                    FontWeight.w500,
                                    kRpOnSurfaceVariant,
                                    lh: 14,
                                  ),
                                ),
                              if (stateOf(r) != log.state) ...[
                                const SizedBox(width: 8),
                                LogStatusChip(state: stateOf(r)),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            r.summary.trim().isEmpty
                                ? 'No summary provided.'
                                : r.summary.trim(),
                            style: rpText(
                              13,
                              FontWeight.w400,
                              kRpOnSurfaceVariant,
                              lh: 19,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (feedback.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Your feedback',
                      style: rpText(12, FontWeight.w600, kRpOnSurface, lh: 16),
                    ),
                    const SizedBox(height: 4),
                    for (final f in feedback.toSet())
                      Text(
                        f,
                        style: rpText(
                          13,
                          FontWeight.w400,
                          kRpOnSurfaceVariant,
                          lh: 18,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: pending
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onRequestChanges,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              foregroundColor: kRpError,
                              side: const BorderSide(color: kRpErrorContainer),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Request changes',
                                maxLines: 1,
                                style: rpText(14, FontWeight.w600, kRpError),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: onApprove,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              backgroundColor: kRpBrand,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const FigmaIcon(
                                    '$kRpAsset/sign_pen.svg',
                                    width: 14.25,
                                    height: 13.5,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Sign & Approve',
                                    maxLines: 1,
                                    style: rpText(
                                      14,
                                      FontWeight.w600,
                                      Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : TextButton(
                      onPressed: onProfile,
                      child: Text(
                        'Open student profile',
                        style: rpText(14, FontWeight.w600, kRpBrand),
                      ),
                    ),
            ),
            if (pending)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextButton(
                  onPressed: onProfile,
                  child: Text(
                    'Open student profile',
                    style: rpText(13, FontWeight.w500, kRpBrand),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

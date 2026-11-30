import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/async_view.dart';
import '../../domain/entities/mentor_report_entry.dart';
import 'report_view_models.dart';
import 'reports_tokens.dart';
import 'week_log_card.dart';

/// "Weekly Student Logs to Sign Off" title row.
class WeeklyLogsTitle extends StatelessWidget {
  const WeeklyLogsTitle({
    super.key,
    required this.showStatus,
    required this.cycleIsCurrent,
    required this.activeWeek,
  });

  final bool showStatus;
  final bool cycleIsCurrent;
  final int activeWeek;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Weekly Student Logs to Sign Off',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: rpText(16, FontWeight.w600, kRpOnSurface, lh: 22),
          ),
        ),
        if (showStatus) ...[
          const SizedBox(width: 8),
          Text(
            cycleIsCurrent ? 'Week $activeWeek Active' : 'Cycle closed',
            style: rpText(11, FontWeight.w500, kRpOnSurfaceVariant, lh: 14),
          ),
        ],
      ],
    ),
  );
}

/// The list of weekly log cards (or loading / error / empty state).
class WeeklyLogsList extends StatelessWidget {
  const WeeklyLogsList({
    super.key,
    required this.logs,
    required this.reportsAsync,
    required this.noPlacements,
    required this.busy,
    required this.onRetry,
    required this.onApprove,
    required this.onView,
  });

  final List<WeekLog>? logs;
  final AsyncValue<List<MentorReportEntry>> reportsAsync;
  final bool noPlacements;
  final Set<String> busy;
  final VoidCallback onRetry;
  final ValueChanged<WeekLog> onApprove;
  final ValueChanged<WeekLog> onView;

  @override
  Widget build(BuildContext context) {
    final logs = this.logs;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: logs == null
          ? AsyncView<List<MentorReportEntry>>(
              value: reportsAsync,
              compact: true,
              onRetry: onRetry,
              data: (_) => const SizedBox.shrink(),
            )
          : logs.isEmpty
          ? Container(
              decoration: kRpCard,
              child: EmptyState(
                compact: true,
                message: noPlacements
                    ? 'No students are placed with you\nin this cycle yet.'
                    : 'No weekly logs submitted yet.\nThey will appear here for your signature.',
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, l) in logs.indexed) ...[
                  // Figma has 0 between log cards (export artefact);
                  // the spec recommends 8, matching header → card 1.
                  if (i > 0) const SizedBox(height: 8),
                  WeekLogCard(
                    log: l,
                    busy: busy.contains(l.key),
                    onApprove: () => onApprove(l),
                    onView: () => onView(l),
                  ),
                ],
              ],
            ),
    );
  }
}

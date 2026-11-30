import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'report_log_parts.dart';
import 'report_view_models.dart';
import 'reports_tokens.dart';

class WeekLogCard extends StatelessWidget {
  const WeekLogCard({
    super.key,
    required this.log,
    required this.busy,
    required this.onApprove,
    required this.onView,
  });

  final WeekLog log;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final pending = log.state == LogState.pending;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: pending ? null : onView,
      child: Container(
        decoration: kRpCard,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportStudentAvatar(placement: log.placement, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.studentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: rpText(
                            14,
                            FontWeight.w600,
                            kRpOnSurface,
                            lh: 20,
                          ),
                        ),
                        if (log.company.isNotEmpty)
                          Text(
                            log.company,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: rpText(
                              13,
                              FontWeight.w400,
                              kRpOnSurfaceVariant,
                              lh: 18,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                LogStatusChip(state: log.state),
              ],
            ),
            const SizedBox(height: 12),
            _LogRow(log: log),
            if (pending) ...[
              const SizedBox(height: 12 + 4),
              SizedBox(
                height: 40,
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        child: GestureDetector(
                          onTap: busy ? null : onApprove,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 150),
                            opacity: busy ? 0.6 : 1,
                            child: Container(
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: kRpBrand,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                                boxShadow: kRpShadow,
                              ),
                              child: busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const FigmaIcon(
                                          '$kRpAsset/sign_pen.svg',
                                          width: 14.25,
                                          height: 13.5,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            'Sign & Approve',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: rpText(
                                              14,
                                              FontWeight.w600,
                                              Colors.white,
                                              lh: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: 'View log',
                      child: GestureDetector(
                        onTap: onView,
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: kRpSurfaceHigh,
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: const FigmaIcon(
                            '$kRpAsset/visibility.svg',
                            width: 16.5,
                            height: 11.25,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.log});

  final WeekLog log;

  @override
  Widget build(BuildContext context) {
    final weekday = log.reviewedAt == null
        ? ''
        : DateFormat('EEEE').format(log.reviewedAt!);
    final hours = log.hours;
    final (
      Widget icon,
      String trailing,
      TextStyle trailingStyle,
    ) = switch (log.state) {
      LogState.pending => (
        const FigmaIcon(
          '$kRpAsset/log_pending_file.svg',
          width: 12,
          height: 15,
        ),
        hours != null
            ? '${rpNum(hours)} hrs logged'
            : '${log.reports.length} ${log.reports.length == 1 ? 'entry' : 'entries'}',
        rpText(11, FontWeight.w500, kRpOnSurfaceVariant, lh: 14),
      ),
      LogState.approved => (
        const FigmaIcon(
          '$kRpAsset/log_approved_file.svg',
          width: 12,
          height: 15,
        ),
        weekday.isEmpty ? 'Stamped' : 'Stamped on $weekday',
        rpText(11, FontWeight.w600, kRpSuccess, lh: 14),
      ),
      LogState.rejected => (
        const FigmaIcon(
          '$kRpAsset/log_pending_file.svg',
          width: 12,
          height: 15,
          color: kRpError,
        ),
        weekday.isEmpty ? 'Sent back' : 'Sent back on $weekday',
        rpText(11, FontWeight.w600, kRpError, lh: 14),
      ),
    };
    return Container(
      height: 38,
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: kRpSurfaceLow,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              log.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: rpText(13, FontWeight.w400, kRpOnSurface, lh: 18),
            ),
          ),
          const SizedBox(width: 8),
          Text(trailing, style: trailingStyle),
        ],
      ),
    );
  }
}

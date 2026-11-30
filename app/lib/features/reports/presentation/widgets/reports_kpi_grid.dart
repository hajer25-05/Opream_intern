import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'reports_tokens.dart';

class ReportsKpiGrid extends StatelessWidget {
  const ReportsKpiGrid({
    super.key,
    required this.attendance,
    required this.attDelta,
    required this.studentCount,
    required this.submitted,
    required this.expected,
    required this.tasksLoading,
    required this.tasksFailed,
    required this.onRetryTasks,
    required this.employer,
    required this.flagged,
    required this.onFlagged,
  });

  final double? attendance;
  final double? attDelta;
  final int studentCount;
  final int? submitted;
  final int? expected;
  final bool tasksLoading;
  final bool tasksFailed;
  final VoidCallback onRetryTasks;
  final double? employer;
  final int flagged;
  final VoidCallback onFlagged;

  /// KPI value; letter-spacing −0.6 only on the % values (spec §5).
  static TextStyle _value({bool pct = false}) =>
      rpText(22, FontWeight.w600, kRpOnSurface, lh: 28, ls: pct ? -0.6 : 0);

  static TextStyle get _sub =>
      rpText(11, FontWeight.w500, kRpOnSurfaceVariant, lh: 14);

  @override
  Widget build(BuildContext context) {
    final up = (attDelta ?? 0) >= 0;
    final deltaColor = up ? kRpSuccess : kRpError;
    final attendanceTile = _KpiTile(
      label: 'Attendance',
      iconBg: kRpSuccessCircle,
      icon: const FigmaIcon(
        '$kRpAsset/kpi_attendance.svg',
        width: 12.833,
        height: 9.917,
      ),
      value: Text(
        attendance == null ? '–' : '${attendance!.toStringAsFixed(1)}%',
        style: _value(pct: true),
      ),
      sub: attDelta != null
          ? Row(
              children: [
                Transform.rotate(
                  angle: up ? 0 : math.pi,
                  child: FigmaIcon(
                    '$kRpAsset/arrow_up.svg',
                    width: 9.333,
                    height: 9.333,
                    color: up ? null : kRpError,
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '${up ? '+' : '-'}${attDelta!.abs().toStringAsFixed(1)}% wk',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: rpText(11, FontWeight.w500, deltaColor, lh: 14),
                  ),
                ),
              ],
            )
          : Text(
              studentCount == 0
                  ? 'No students yet'
                  : 'Across $studentCount ${studentCount == 1 ? 'student' : 'students'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _sub,
            ),
    );

    final pct = (expected ?? 0) > 0 ? submitted! * 100 / expected! : null;
    final submissionsTile = _KpiTile(
      label: 'Submissions',
      iconBg: kRpPrimaryContainer,
      icon: const FigmaIcon(
        '$kRpAsset/kpi_submissions.svg',
        width: 11.667,
        height: 11.667,
      ),
      value: Text(
        pct == null ? '–' : '${pct.round()}%',
        style: _value(pct: pct != null),
      ),
      sub: tasksFailed
          ? Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRetryTasks,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Couldn\'t load',
                      style: rpText(11, FontWeight.w500, kRpError, lh: 14),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.refresh_rounded,
                      size: 13,
                      color: kRpError,
                    ),
                  ],
                ),
              ),
            )
          : Text(
              tasksLoading
                  ? 'Loading…'
                  : (expected ?? 0) == 0
                  ? 'No tasks assigned'
                  : '$submitted of $expected logged',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _sub,
            ),
    );

    final employerTile = _KpiTile(
      label: 'Employer Score',
      iconBg: kRpWarnCircle,
      icon: const FigmaIcon(
        '$kRpAsset/kpi_employer_star.svg',
        width: 11.667,
        height: 11.083,
      ),
      value: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            employer == null ? '–' : employer!.toStringAsFixed(1),
            style: _value(),
          ),
          const SizedBox(width: 4),
          Text(
            '/ 5.0',
            style: rpText(11, FontWeight.w500, kRpOnSurfaceVariant, lh: 14),
          ),
        ],
      ),
      sub: employer == null
          ? Text('Not rated yet', style: _sub)
          : _Stars(value: employer!),
    );

    final flaggedTile = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onFlagged,
      child: _KpiTile(
        label: 'Needs Action',
        iconBg: kRpErrorContainer,
        icon: const FigmaIcon(
          '$kRpAsset/priority_high.svg',
          width: 2.333,
          height: 10.5,
        ),
        value: Text(
          '$flagged',
          style: _value().copyWith(
            color: flagged > 0 ? kRpError : kRpOnSurface,
          ),
        ),
        sub: Text(
          flagged == 1 ? 'Student flagged' : 'Students flagged',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _sub,
        ),
      ),
    );

    Widget row(Widget a, Widget b) => SizedBox(
      height: 102,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          row(attendanceTile, submissionsTile),
          const SizedBox(height: 6),
          row(employerTile, flaggedTile),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.iconBg,
    required this.icon,
    required this.value,
    required this.sub,
  });

  final String label;
  final Color iconBg;
  final Widget icon;
  final Widget value;
  final Widget sub;

  @override
  Widget build(BuildContext context) => Container(
    decoration: kRpCard,
    padding: const EdgeInsets.all(12),
    // 12 + 24 + (8 + 28 + 4 + 14) + 12 = 102 (spec §5).
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          height: 24,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: rpText(
                    11,
                    FontWeight.w500,
                    kRpOnSurfaceVariant,
                    lh: 14,
                  ),
                ),
              ),
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 28,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: value,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 14,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: sub,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final halves = (value * 2).round().clamp(0, 10);
    // Figma: Row(gap 2) of 10x9.5 stars (pitch 12). No empty-star asset
    // exists, so unearned stars reuse the full star at 25% opacity.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++) ...[
          if (i > 0) const SizedBox(width: 2),
          if (halves >= (i + 1) * 2)
            const FigmaIcon('$kRpAsset/star_full.svg', width: 10, height: 9.5)
          else if (halves == i * 2 + 1)
            const FigmaIcon('$kRpAsset/star_half.svg', width: 10, height: 9.5)
          else
            FigmaIcon(
              '$kRpAsset/star_full.svg',
              width: 10,
              height: 9.5,
              color: kRpWarnDot.withValues(alpha: 0.25),
            ),
        ],
      ],
    );
  }
}

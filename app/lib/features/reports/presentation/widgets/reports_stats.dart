import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../attendance/domain/entities/attendance_record.dart';
import '../../../placements/domain/entities/placement.dart';
import 'report_view_models.dart';

/// The cycle list, the resolved (selected or default) cycle and its placements.
class ResolvedCycle {
  const ResolvedCycle({
    required this.cycles,
    required this.cycle,
    required this.placements,
  });

  final List<ReportCycle> cycles;
  final ReportCycle cycle;
  final List<Placement> placements;
}

/// Cycles every placement spans ([start, end ?? now]), plus the current one.
/// A placement belongs to every cycle its date range overlaps, so one that
/// started last term and is still running shows in the current cycle too.
ResolvedCycle resolveCycle({
  required List<Placement> allPlacements,
  required DateTime now,
  required ReportCycle? selected,
}) {
  final currentCycle = ReportCycle.of(now);
  final cycleSet = <ReportCycle>{currentCycle};
  for (final p in allPlacements) {
    final (from, to) = rpSpan(p, now);
    var c = ReportCycle.of(from);
    for (var i = 0; i < 24 && c.overlaps(from, to); i++, c = c.next) {
      cycleSet.add(c);
    }
  }
  final cycles = cycleSet.toList()..sort((a, b) => b.start.compareTo(a.start));
  List<Placement> inCycle(ReportCycle c) => allPlacements.where((p) {
    final (from, to) = rpSpan(p, now);
    return c.overlaps(from, to);
  }).toList();
  // Default: the current cycle when it has placements, otherwise the most
  // recent cycle (not in the future) that does.
  ReportCycle defaultCycle() {
    if (allPlacements.isEmpty || inCycle(currentCycle).isNotEmpty) {
      return currentCycle;
    }
    for (final c in cycles) {
      if (!c.start.isAfter(now) && inCycle(c).isNotEmpty) return c;
    }
    return cycles.firstWhere(
      (c) => inCycle(c).isNotEmpty,
      orElse: () => currentCycle,
    );
  }

  final cycle = selected != null && cycles.contains(selected)
      ? selected
      : defaultCycle();
  return ResolvedCycle(
    cycles: cycles,
    cycle: cycle,
    placements: inCycle(cycle),
  );
}

/// Attendance aggregated per ISO week across all placements in the cycle.
class AttendanceStats {
  const AttendanceStats({
    required this.loading,
    required this.errors,
    required this.bars,
    required this.presentAll,
    required this.totalAll,
  });

  final bool loading;
  final int errors;
  final List<WeekBar> bars;
  final int presentAll;
  final int totalAll;
}

AttendanceStats computeAttendanceStats({
  required List<AsyncValue<List<AttendanceRecord>>> perPlacement,
  required ReportCycle cycle,
  required DateTime cycleStart,
  required DateTime now,
}) {
  var loading = false;
  var errors = 0;
  final weekly = <DateTime, List<int>>{}; // weekStart -> [present, total]
  var presentAll = 0;
  var totalAll = 0;
  for (final av in perPlacement) {
    if (av.hasError && !av.hasValue) errors++;
    final recs = av.value;
    if (recs == null) {
      if (av.isLoading) loading = true;
      continue;
    }
    for (final r in recs) {
      final d = r.date ?? r.checkInAt;
      if (d == null) continue;
      final c = weekly.putIfAbsent(rpWeekStart(d), () => [0, 0]);
      c[1]++;
      totalAll++;
      if (r.isPresent) {
        c[0]++;
        presentAll++;
      }
    }
  }
  final weekKeys =
      weekly.keys
          .where(
            (w) =>
                !w.isAfter(now) &&
                w.isBefore(cycle.end) &&
                w.add(const Duration(days: 7)).isAfter(cycle.start),
          )
          .toList()
        ..sort();
  final bars = [
    for (final w in weekKeys.skip(math.max(0, weekKeys.length - 4)))
      WeekBar(rpWeekNo(cycleStart, w), w, weekly[w]![0] * 100 / weekly[w]![1]),
  ];
  return AttendanceStats(
    loading: loading,
    errors: errors,
    bars: bars,
    presentAll: presentAll,
    totalAll: totalAll,
  );
}

/// Client-side KPIs (mentors are forbidden on /api/kpis).
class ReportKpis {
  const ReportKpis({
    required this.attendance,
    required this.attDelta,
    required this.employer,
    required this.flagged,
  });

  final double? attendance;
  final double? attDelta;
  final double? employer;
  final int flagged;
}

ReportKpis computeReportKpis({
  required List<Placement> placements,
  required AttendanceStats att,
}) {
  final rates = placements
      .map((p) => p.attendanceRate)
      .whereType<double>()
      .toList();
  double? attendance = rates.isNotEmpty
      ? rates.reduce((a, b) => a + b) / rates.length
      : null;
  if (attendance == null && att.totalAll > 0) {
    attendance = att.presentAll * 100 / att.totalAll;
  }
  final bars = att.bars;
  final double? attDelta = bars.length >= 2
      ? bars.last.pct - bars[bars.length - 2].pct
      : null;
  final scores = placements
      .map((p) => p.performanceScore)
      .whereType<double>()
      .map((s) => s > 5 ? s / 20 : s)
      .toList();
  final double? employer = scores.isNotEmpty
      ? scores.reduce((a, b) => a + b) / scores.length
      : null;
  return ReportKpis(
    attendance: attendance,
    attDelta: attDelta,
    employer: employer,
    flagged: placements.where((p) => p.atRisk).length,
  );
}

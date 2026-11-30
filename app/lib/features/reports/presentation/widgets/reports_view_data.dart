import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../../tasks/domain/entities/mentor_task_entry.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/mentor_report_entry.dart';
import '../providers/reports_providers.dart';
import 'report_view_models.dart';
import 'reports_stats.dart';
import 'week_log_builder.dart';

/// Everything the mentor reports screen derives from providers + local
/// session state, computed once per build.
class ReportsViewData {
  const ReportsViewData({
    required this.placementsAsync,
    required this.reportsAsync,
    required this.tasksAsync,
    required this.now,
    required this.cycles,
    required this.cycle,
    required this.cycleIsCurrent,
    required this.placements,
    required this.activeWeek,
    required this.logs,
    required this.pendingCount,
    required this.att,
    required this.kpis,
    required this.submitted,
    required this.expected,
  });

  final AsyncValue<List<Placement>> placementsAsync;
  final AsyncValue<List<MentorReportEntry>> reportsAsync;
  final AsyncValue<List<MentorTaskEntry>> tasksAsync;
  final DateTime now;
  final List<ReportCycle> cycles;
  final ReportCycle cycle;
  final bool cycleIsCurrent;
  final List<Placement> placements;
  final int activeWeek;
  final List<WeekLog>? logs;
  final int pendingCount;
  final AttendanceStats att;
  final ReportKpis kpis;
  final int? submitted;
  final int? expected;

  bool get reportsLoaded => reportsAsync.value != null;

  List<MentorTaskEntry>? get tasks => tasksAsync.value;
}

/// Watches the providers and derives the cycle, weekly logs, attendance and
/// KPI numbers (see buildWeekLogs / computeAttendanceStats /
/// computeReportKpis).
ReportsViewData buildReportsViewData(
  WidgetRef ref, {
  required ReportCycle? selected,
  required LogState Function(DailyReport) stateOf,
  required DateTime? Function(DailyReport) reviewedAtOf,
}) {
  final placementsAsync = ref.watch(mentorPlacementsProvider);
  final reportsAsync = ref.watch(mentorReportEntriesProvider);
  final tasksAsync = ref.watch(mentorTaskEntriesProvider);
  final allPlacements = placementsAsync.value ?? const <Placement>[];

  final now = ref.watch(mentorReportsClockProvider)();
  final resolved = resolveCycle(
    allPlacements: allPlacements,
    now: now,
    selected: selected,
  );
  final cycle = resolved.cycle;
  final cycleIsCurrent = cycle.isCurrentAt(now);
  final placements = resolved.placements;
  final ids = placements.map((p) => p.id).toSet();

  final starts =
      placements.map((p) => p.startDate).whereType<DateTime>().toList()..sort();
  final cycleStart = starts.isNotEmpty ? starts.first : cycle.start;
  final activeWeek = rpWeekNo(
    cycleStart,
    cycleIsCurrent ? now : cycle.end.subtract(const Duration(days: 1)),
  );

  List<WeekLog>? logs;
  var pendingCount = 0;
  final reports = reportsAsync.value;
  if (reports != null) {
    final built = buildWeekLogs(
      reports: reports,
      placementIds: ids,
      hasPlacements: allPlacements.isNotEmpty,
      now: now,
      cycleStart: cycleStart,
      stateOf: stateOf,
      reviewedAtOf: reviewedAtOf,
    );
    logs = built.logs;
    pendingCount = built.pendingCount;
  }

  // Attendance per ISO week across all placements in the cycle.
  final att = computeAttendanceStats(
    perPlacement: [
      for (final p in placements) ref.watch(placementAttendanceProvider(p.id)),
    ],
    cycle: cycle,
    cycleStart: cycleStart,
    now: now,
  );

  // KPIs are computed client-side: mentors are forbidden on /api/kpis.
  final kpis = computeReportKpis(placements: placements, att: att);

  int? expected;
  int? submitted;
  final tasks = tasksAsync.value;
  if (tasks != null) {
    final inCycle = tasks.where((e) => ids.contains(e.placement.id)).toList();
    expected = inCycle.length;
    submitted = inCycle.where((e) => e.submissions.isNotEmpty).length;
  }

  return ReportsViewData(
    placementsAsync: placementsAsync,
    reportsAsync: reportsAsync,
    tasksAsync: tasksAsync,
    now: now,
    cycles: resolved.cycles,
    cycle: cycle,
    cycleIsCurrent: cycleIsCurrent,
    placements: placements,
    activeWeek: activeWeek,
    logs: logs,
    pendingCount: pendingCount,
    att: att,
    kpis: kpis,
    submitted: submitted,
    expected: expected,
  );
}

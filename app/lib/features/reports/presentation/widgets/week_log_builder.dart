import '../../../placements/domain/entities/placement.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/mentor_report_entry.dart';
import 'report_view_models.dart';

/// Groups report entries into per-student weekly logs. Every pending week gets
/// its own card (so each one the pill counts can be acted on); students with
/// nothing pending show their latest week. Sorted: pending first, then most
/// recent, then by name.
({List<WeekLog> logs, int pendingCount}) buildWeekLogs({
  required List<MentorReportEntry> reports,
  required Set<String> placementIds,
  required bool hasPlacements,
  required DateTime now,
  required DateTime cycleStart,
  required LogState Function(DailyReport) stateOf,
  required DateTime? Function(DailyReport) reviewedAtOf,
}) {
  var pendingCount = 0;
  final byStudent = <String, Map<DateTime, List<DailyReport>>>{};
  final placementOf = <String, Placement>{};
  for (final e in reports) {
    if (!placementIds.contains(e.placement.id) && hasPlacements) continue;
    final d = e.report.date ?? now;
    placementOf[e.placement.id] = e.placement;
    byStudent
        .putIfAbsent(e.placement.id, () => {})
        .putIfAbsent(rpWeekStart(d), () => [])
        .add(e.report);
  }
  final logs = <WeekLog>[];
  for (final entry in byStudent.entries) {
    final p = placementOf[entry.key]!;
    final weeks = entry.value.keys.toList()..sort();
    WeekLog build(DateTime ws) {
      final rs = entry.value[ws]!
        ..sort((a, b) => (a.date ?? now).compareTo(b.date ?? now));
      final log = WeekLog(
        placement: p,
        weekStart: ws,
        reports: rs,
        week: rpWeekNo(p.startDate ?? cycleStart, ws),
      );
      final states = rs.map(stateOf).toSet();
      log.state = states.contains(LogState.pending)
          ? LogState.pending
          : (states.contains(LogState.rejected) &&
                    !states.contains(LogState.approved)
                ? LogState.rejected
                : (states.contains(LogState.approved)
                      ? LogState.approved
                      : LogState.rejected));
      final reviewed = rs.map(reviewedAtOf).whereType<DateTime>().toList()
        ..sort();
      log.reviewedAt = reviewed.isNotEmpty ? reviewed.last : rs.last.date;
      return log;
    }

    final built = [for (final ws in weeks) build(ws)];
    final pendingWeeks = built
        .where((l) => l.state == LogState.pending)
        .toList();
    if (pendingWeeks.isNotEmpty) {
      logs.addAll(pendingWeeks);
      pendingCount += pendingWeeks.length;
    } else {
      logs.add(built.last);
    }
  }
  logs.sort((a, b) {
    final s = (a.state == LogState.pending ? 0 : 1).compareTo(
      b.state == LogState.pending ? 0 : 1,
    );
    if (s != 0) return s;
    final w = b.weekStart.compareTo(a.weekStart);
    return w != 0 ? w : a.studentName.compareTo(b.studentName);
  });
  return (logs: logs, pendingCount: pendingCount);
}

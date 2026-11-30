import 'dart:math' as math;

import '../../../placements/domain/entities/placement.dart';
import '../../domain/entities/daily_report.dart';

// ------------------------------------------------------------------ helpers

/// Monday of the ISO week containing [d].
DateTime rpWeekStart(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));

int rpDaysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// 1-based week number of [d] counted from the week of [start].
int rpWeekNo(DateTime start, DateTime d) =>
    math.max(1, rpDaysBetween(rpWeekStart(start), rpWeekStart(d)) ~/ 7 + 1);

String rpNum(num v, [int digits = 1]) {
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(digits);
}

/// The date range a placement covers: [start, end ?? now] (never inverted).
(DateTime, DateTime) rpSpan(Placement p, DateTime now) {
  final from = p.startDate ?? now;
  var to = p.endDate ?? now;
  if (to.isBefore(from)) to = from;
  return (from, to);
}

/// An academic cycle derived from placement dates (the mentor cannot read
/// /api/seasons-scoped KPIs, so cycles are computed client-side).
class ReportCycle {
  const ReportCycle(this.title, this.start, this.end);

  final String title;
  final DateTime start;
  final DateTime end; // exclusive

  /// Egyptian academic calendar: Semester 1 runs Sep–Jan (its finals sit in
  /// January, so a January date still belongs to the previous year's Fall),
  /// Semester 2 Feb–May, Summer Term Jun–Aug.
  static ReportCycle of(DateTime d) {
    final y = d.year;
    final m = d.month;
    if (m >= 9) {
      return ReportCycle(
        'Semester 1 - Fall $y',
        DateTime(y, 9),
        DateTime(y + 1, 2),
      );
    }
    if (m == 1) {
      return ReportCycle(
        'Semester 1 - Fall ${y - 1}',
        DateTime(y - 1, 9),
        DateTime(y, 2),
      );
    }
    if (m <= 5) {
      return ReportCycle(
        'Semester 2 - Spring $y',
        DateTime(y, 2),
        DateTime(y, 6),
      );
    }
    return ReportCycle('Summer Term $y', DateTime(y, 6), DateTime(y, 9));
  }

  ReportCycle get next => of(end);

  bool isCurrentAt(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  /// True when the inclusive range [from, to] overlaps this cycle.
  bool overlaps(DateTime from, DateTime to) =>
      from.isBefore(end) && !to.isBefore(start);

  @override
  bool operator ==(Object other) =>
      other is ReportCycle && other.title == title;

  @override
  int get hashCode => title.hashCode;
}

enum LogState { pending, approved, rejected }

/// Maps a free-form report status string to a [LogState].
LogState logStateOfStatus(String status) {
  final s = status.toLowerCase();
  if (s.contains('reject') ||
      s.contains('revis') ||
      s.contains('return') ||
      s.contains('change')) {
    return LogState.rejected;
  }
  if (s.contains('accept') ||
      s.contains('approv') ||
      s.contains('signed') ||
      s.contains('stamp') ||
      s == 'reviewed') {
    return LogState.approved;
  }
  return LogState.pending;
}

/// All reports one student logged in one ISO week.
class WeekLog {
  WeekLog({
    required this.placement,
    required this.weekStart,
    required this.reports,
    required this.week,
  });

  final Placement placement;
  final DateTime weekStart;
  final List<DailyReport> reports;
  final int week;
  LogState state = LogState.pending;
  DateTime? reviewedAt;

  String get key => '${placement.id}|${weekStart.toIso8601String()}';

  String get title => 'Week $week Field Progress Log';

  num? get hours {
    final h = reports.map((r) => r.hoursWorked).whereType<num>().toList();
    if (h.isEmpty) return null;
    return h.fold<num>(0, (a, b) => a + b);
  }

  String get studentName => placement.student.name.isNotEmpty
      ? placement.student.name
      : reports.first.student.name;

  String get company => placement.companyName.isNotEmpty
      ? placement.companyName
      : (reports.first.companyName ?? '');
}

class WeekBar {
  const WeekBar(this.week, this.weekStart, this.pct);

  final int week;
  final DateTime weekStart;
  final double pct;
}

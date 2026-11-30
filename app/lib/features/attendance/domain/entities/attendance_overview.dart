import 'attendance_record.dart';

/// Minimum attendance before a student is flagged "At risk" (SRS M13).
const kAttendanceThreshold = 75.0;

/// A student's attendance in one placement: the records plus counts and the
/// attendance rate (rate = (present + late) / (present + late + absent);
/// excused sessions are left out of the denominator).
class AttendanceOverview {
  AttendanceOverview({
    required this.records,
    required this.present,
    required this.late,
    required this.absent,
    required this.excused,
    this.rate,
  });

  final List<AttendanceRecord> records;
  final int present;
  final int late;
  final int absent;
  final int excused;

  /// 0..100, null when nothing has been recorded yet.
  final double? rate;

  int get attended => present + late;

  int get counted => present + late + absent;

  bool get atRisk => rate != null && rate! < kAttendanceThreshold;
}

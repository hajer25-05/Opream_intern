import '../../../placements/domain/entities/placement.dart';
import 'daily_report.dart';

/// A report with its placement, for the mentor's Reports tab.
class MentorReportEntry {
  MentorReportEntry({required this.report, required this.placement});

  final DailyReport report;
  final Placement placement;
}

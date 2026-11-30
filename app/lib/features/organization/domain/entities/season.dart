/// Internship season. Status: Draft → Published → Closed → Archived (only one
/// Published at a time).
class Season {
  Season({
    required this.id,
    required this.title,
    required this.status,
    this.startDate,
    this.endDate,
    this.maxApplicationsPerStudent,
    this.attendanceThreshold,
    this.passThreshold,
    this.closedAt,
  });

  final String id;
  final String title;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? maxApplicationsPerStudent;

  /// Percentages (0..100).
  final double? attendanceThreshold;
  final double? passThreshold;
  final DateTime? closedAt;

  bool get isPublished => status.toLowerCase() == 'published';

  bool get isDraft => status.toLowerCase() == 'draft';

  /// Whether [at] (default now) falls inside the season dates.
  bool isRunning([DateTime? at]) {
    final now = at ?? DateTime.now();
    if (startDate == null || endDate == null) return false;
    return !now.isBefore(startDate!) && !now.isAfter(endDate!);
  }
}

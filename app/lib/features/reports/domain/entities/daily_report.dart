import '../../../placements/domain/entities/student_ref.dart';

/// A student's daily training report.
class DailyReport {
  DailyReport({
    required this.id,
    required this.student,
    this.date,
    this.summary = '',
    this.hoursWorked,
    this.status = '',
    this.feedback,
    this.companyName,
    this.placementId,
    this.submittedAt,
    this.reviewedAt,
  });

  final String id;
  final StudentRef student;

  /// The worked day (usually without a time part).
  final DateTime? date;
  final String summary;
  final num? hoursWorked;
  final String status;
  final String? feedback;
  final String? companyName;
  final String? placementId;

  /// When the report was submitted (falls back to its creation / last update
  /// time).
  final DateTime? submittedAt;

  /// When the report was reviewed / signed (falls back to its last update).
  final DateTime? reviewedAt;

  bool get isApproved {
    final s = status.toLowerCase();
    return s.contains('accept') ||
        s.contains('approv') ||
        s.contains('sign') ||
        s.contains('review');
  }

  /// Awaiting mentor review. Report states are Draft, Submitted, Approved,
  /// Returned — Draft (not sent yet) and Returned (back with the student) are
  /// not pending.
  bool get isPending {
    final s = status.toLowerCase();
    return !isApproved &&
        !s.contains('reject') &&
        !s.contains('return') &&
        !s.contains('draft');
  }

  /// Sent back to the student for changes.
  bool get isReturned => status.toLowerCase().contains('return');
}

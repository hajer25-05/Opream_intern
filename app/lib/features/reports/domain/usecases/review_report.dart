import '../repositories/reports_repository.dart';

/// Accepts (`decision: 'accept'`) or returns (`'reject'`) a daily report.
class ReviewReport {
  const ReviewReport(this._repository);

  final ReportsRepository _repository;

  Future<void> call(
    String reportId, {
    required String decision,
    String? feedback,
  }) => _repository.reviewReport(
    reportId,
    decision: decision,
    feedback: feedback,
  );
}

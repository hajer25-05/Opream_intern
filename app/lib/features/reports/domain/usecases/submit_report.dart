import '../repositories/reports_repository.dart';

/// A student submits a daily report.
class SubmitReport {
  const SubmitReport(this._repository);

  final ReportsRepository _repository;

  Future<void> call({
    required DateTime date,
    required String summary,
    required num hours,
  }) => _repository.submitReport(date: date, summary: summary, hours: hours);
}

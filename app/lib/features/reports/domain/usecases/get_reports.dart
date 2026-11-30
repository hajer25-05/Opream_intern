import '../entities/daily_report.dart';
import '../repositories/reports_repository.dart';

class GetReports {
  const GetReports(this._repository);

  final ReportsRepository _repository;

  Future<List<DailyReport>> call(String placementId) =>
      _repository.getReports(placementId);
}

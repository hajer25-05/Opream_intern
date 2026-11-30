import '../../domain/entities/daily_report.dart';
import '../../domain/entities/export_job.dart';
import '../../domain/entities/kpis.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_data_source.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._remote);

  final ReportsRemoteDataSource _remote;

  @override
  Future<List<DailyReport>> getReports(String placementId) =>
      _remote.reports(placementId);

  @override
  Future<void> reviewReport(
    String reportId, {
    required String decision,
    String? feedback,
  }) => _remote.reviewReport(reportId, decision: decision, feedback: feedback);

  @override
  Future<void> submitReport({
    required DateTime date,
    required String summary,
    required num hours,
  }) => _remote.submitReport(date: date, summary: summary, hours: hours);

  @override
  Future<Kpis> getKpis() => _remote.kpis();

  @override
  Future<ExportJob> createExport(String type) => _remote.createExport(type);
}

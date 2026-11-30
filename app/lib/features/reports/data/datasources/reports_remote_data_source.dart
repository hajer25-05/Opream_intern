import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/export_job.dart';
import '../../domain/entities/kpis.dart';
import '../models/report_models.dart';

class ReportsRemoteDataSource extends CachedRemoteSource {
  ReportsRemoteDataSource(super.api, super.cache);

  Future<List<DailyReport>> reports(
    String placementId, {
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/placements/$placementId/reports',
    keys: ['reports'],
    limit: limit,
  )).map(dailyReportFromJson).toList();

  Future<void> reviewReport(
    String reportId, {
    required String decision,
    String? feedback,
  }) => api.post(
    '/api/reports/$reportId/review',
    body: {
      'decision': decision,
      if (feedback != null && feedback.isNotEmpty) 'feedback': feedback,
    },
  );

  Future<void> submitReport({
    required DateTime date,
    required String summary,
    required num hours,
  }) => api.post(
    '/api/reports',
    body: {
      'date': date.toUtc().toIso8601String(),
      'summary': summary,
      'hoursWorked': hours,
    },
  );

  Future<Kpis> kpis() async =>
      kpisFromJson(J.obj(await cachedGet('/api/kpis')));

  Future<ExportJob> createExport(String type) async => exportJobFromJson(
    J.obj(await api.post('/api/exports', body: {'type': type})),
  );
}

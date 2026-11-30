import '../entities/daily_report.dart';
import '../entities/export_job.dart';
import '../entities/kpis.dart';

abstract interface class ReportsRepository {
  /// `GET /api/placements/:id/reports`.
  Future<List<DailyReport>> getReports(String placementId);

  /// `POST /api/reports/:id/review` (`decision`: `accept` | `reject`).
  Future<void> reviewReport(
    String reportId, {
    required String decision,
    String? feedback,
  });

  /// `POST /api/reports` (student).
  Future<void> submitReport({
    required DateTime date,
    required String summary,
    required num hours,
  });

  /// `GET /api/kpis`.
  Future<Kpis> getKpis();

  /// `POST /api/exports`.
  Future<ExportJob> createExport(String type);
}

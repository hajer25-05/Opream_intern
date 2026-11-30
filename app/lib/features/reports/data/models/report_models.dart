import '../../../../core/network/json.dart';
import '../../../placements/data/models/placement_models.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/export_job.dart';
import '../../domain/entities/kpis.dart';

DailyReport dailyReportFromJson(Json j) {
  final company = J.name(j, [
    'company.name',
    'companyName',
    'placement.company.name',
  ]);
  return DailyReport(
    id: J.id(j, ['reportId']),
    student: studentRefFromAny(j),
    date: J.date(j, ['date', 'reportDate', 'createdAt']),
    summary: J.str(j, ['summary', 'content', 'text', 'description']),
    hoursWorked: J.numberOrNull(j, ['hoursWorked', 'hours']),
    status: J.str(j, ['status'], 'Pending'),
    feedback: J.strOrNull(j, ['feedback', 'reviewNote']),
    companyName: company.isEmpty ? null : company,
    placementId: J.ref(j, ['placementId', 'placement']),
    submittedAt: J.date(j, ['submittedAt', 'createdAt', 'updatedAt']),
    reviewedAt: J.date(j, [
      'reviewedAt',
      'approvedAt',
      'signedAt',
      'review.createdAt',
      'updatedAt',
    ]),
  );
}

/// `GET /api/kpis` — the KPIs object may be wrapped in `kpis` / `metrics`.
Kpis kpisFromJson(Json j) {
  final body = J.child(j, ['kpis', 'metrics']) ?? j;
  final values = <String, double>{};
  for (final k in body.keys) {
    final v = J.numberOrNull(body, [k]);
    if (v != null) values[k] = v;
  }
  return Kpis(values);
}

ExportJob exportJobFromJson(Json j) => ExportJob(status: J.str(j, ['status']));

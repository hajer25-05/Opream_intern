import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/reports_remote_data_source.dart';
import '../data/repositories/reports_repository_impl.dart';
import '../domain/repositories/reports_repository.dart';
import '../domain/usecases/create_export.dart';
import '../domain/usecases/get_kpis.dart';
import '../domain/usecases/get_reports.dart';
import '../domain/usecases/review_report.dart';
import '../domain/usecases/submit_report.dart';

final reportsRemoteDataSourceProvider = Provider(
  (ref) => ReportsRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(reportsRemoteDataSourceProvider)),
);

final getReportsProvider = Provider(
  (ref) => GetReports(ref.watch(reportsRepositoryProvider)),
);
final reviewReportProvider = Provider(
  (ref) => ReviewReport(ref.watch(reportsRepositoryProvider)),
);
final submitReportProvider = Provider(
  (ref) => SubmitReport(ref.watch(reportsRepositoryProvider)),
);
final getKpisProvider = Provider(
  (ref) => GetKpis(ref.watch(reportsRepositoryProvider)),
);
final createExportProvider = Provider(
  (ref) => CreateExport(ref.watch(reportsRepositoryProvider)),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../placements/presentation/providers/placements_providers.dart';
import '../../di/reports_di.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/kpis.dart';
import '../../domain/entities/mentor_report_entry.dart';

final placementReportsProvider = FutureProvider.autoDispose
    .family<List<DailyReport>, String>(
      (ref, id) => ref.watch(getReportsProvider)(id),
    );

/// Every report of the mentor's placements, newest first.
final mentorReportEntriesProvider =
    FutureProvider.autoDispose<List<MentorReportEntry>>((ref) async {
      final getReports = ref.watch(getReportsProvider);
      final placements = await ref.watch(mentorPlacementsProvider.future);
      final lists = await Future.wait(
        placements.map((p) async {
          try {
            return (await getReports(
              p.id,
            )).map((r) => MentorReportEntry(report: r, placement: p)).toList();
          } catch (_) {
            return <MentorReportEntry>[];
          }
        }),
      );
      final all = lists.expand((e) => e).toList()
        ..sort(
          (a, b) => (b.report.date ?? DateTime(0)).compareTo(
            a.report.date ?? DateTime(0),
          ),
        );
      return all;
    });

final mentorKpisProvider = FutureProvider.autoDispose<Kpis>(
  (ref) => ref.watch(getKpisProvider)(),
);

/// Clock used by the Reports screen (cycle selection, "Week n Active",
/// review timestamps). Overridden in tests so goldens do not depend on the
/// run date.
final mentorReportsClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

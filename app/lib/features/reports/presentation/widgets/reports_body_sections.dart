import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';
import '../providers/reports_providers.dart';
import 'compliance_card.dart';
import 'report_cycle_card.dart';
import 'report_view_models.dart';
import 'reports_header.dart';
import 'reports_kpi_grid.dart';
import 'reports_view_data.dart';
import 'weekly_logs_pill.dart';
import 'weekly_logs_section.dart';

/// Header, cycle card and the "weekly logs" pill (top of the tab).
class ReportsTopSection extends StatelessWidget {
  const ReportsTopSection({
    super.key,
    required this.greeting,
    required this.data,
    required this.exporting,
    required this.onPickCycle,
    required this.onExport,
    required this.onScrollToLogs,
  });

  final String greeting;
  final ReportsViewData data;
  final bool exporting;
  final VoidCallback onPickCycle;
  final VoidCallback onExport;
  final VoidCallback onScrollToLogs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportsHeader(
          greeting: greeting,
          onBell: () => context.push(Routes.notifications),
        ),
        ReportCycleCard(
          title: data.cycle.title,
          // Spec: the dot marks a "new or ready report". Exports are async and
          // their status is not pushed to mentors, so "new" here means the
          // reports export would include weekly logs still awaiting signature.
          showDot: data.pendingCount > 0,
          exporting: exporting,
          onPick: onPickCycle,
          onDownload: onExport,
        ),
        const SizedBox(height: 22),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: WeeklyLogsPill(
              count: data.reportsLoaded ? data.pendingCount : null,
              onTap: onScrollToLogs,
            ),
          ),
        ),
        const SizedBox(height: 9),
      ],
    );
  }
}

/// KPI grid, weekly logs list and compliance card (needs placements loaded).
class ReportsContentSection extends ConsumerWidget {
  const ReportsContentSection({
    super.key,
    required this.data,
    required this.logsKey,
    required this.busy,
    required this.onApprove,
    required this.onView,
  });

  final ReportsViewData data;
  final GlobalKey logsKey;
  final Set<String> busy;
  final void Function(WeekLog) onApprove;
  final void Function(WeekLog) onView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placements = data.placements;
    final kpis = data.kpis;
    final att = data.att;
    final bars = att.bars;
    final tasks = data.tasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportsKpiGrid(
          attendance: kpis.attendance,
          attDelta: kpis.attDelta,
          studentCount: placements.length,
          submitted: data.submitted,
          expected: data.expected,
          tasksLoading: tasks == null && !data.tasksAsync.hasError,
          tasksFailed: tasks == null && data.tasksAsync.hasError,
          onRetryTasks: () => ref.invalidate(mentorTaskEntriesProvider),
          employer: kpis.employer,
          flagged: kpis.flagged,
          onFlagged: () => context.go(Routes.mentorStudents),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: logsKey,
          child: WeeklyLogsTitle(
            showStatus: placements.isNotEmpty,
            cycleIsCurrent: data.cycleIsCurrent,
            activeWeek: data.activeWeek,
          ),
        ),
        const SizedBox(height: 8),
        WeeklyLogsList(
          logs: data.logs,
          reportsAsync: data.reportsAsync,
          noPlacements: placements.isEmpty,
          busy: busy,
          onRetry: () => ref.invalidate(mentorReportEntriesProvider),
          onApprove: onApprove,
          onView: onView,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ComplianceCard(
            bars: bars,
            loading: att.loading && bars.isEmpty,
            failed: placements.isNotEmpty && att.errors == placements.length,
            currentWeekStart: rpWeekStart(data.now),
          ),
        ),
      ],
    );
  }
}

/// Loading/error view while placements have no value yet.
class ReportsPlacementsGate extends ConsumerWidget {
  const ReportsPlacementsGate({super.key, required this.data});

  final ReportsViewData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<List<Placement>>(
      value: data.placementsAsync,
      onRetry: () => ref.invalidate(mentorPlacementsProvider),
      data: (_) => const SizedBox.shrink(),
    );
  }
}

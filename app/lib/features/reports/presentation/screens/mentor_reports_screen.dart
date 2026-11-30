import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/components/components.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';
import '../../domain/entities/daily_report.dart';
import '../providers/reports_providers.dart';
import '../widgets/cycle_sheet.dart';
import '../widgets/report_actions.dart';
import '../widgets/report_view_models.dart';
import '../widgets/reports_body_sections.dart';
import '../widgets/reports_tokens.dart';
import '../widgets/reports_view_data.dart';
import '../widgets/week_log_sheet.dart';

// ------------------------------------------------------------------ screen

/// Mentor "Reports" tab — weekly logs sign-off + compliance (Figma 77:9198).
class MentorReportsScreen extends ConsumerStatefulWidget {
  const MentorReportsScreen({super.key});

  @override
  ConsumerState<MentorReportsScreen> createState() =>
      _MentorReportsScreenState();
}

class _MentorReportsScreenState extends ConsumerState<MentorReportsScreen> {
  ReportCycle? _selected;
  final _busy = <String>{};
  final _local = <String, String>{}; // reportId -> status set by this session
  final _localReviewed = <String, DateTime>{};
  final _logsKey = GlobalKey();
  bool _exporting = false;

  Future<void> _refresh() async {
    ref.invalidate(mentorPlacementsProvider);
    ref.invalidate(mentorReportEntriesProvider);
    ref.invalidate(mentorTaskEntriesProvider);
    ref.invalidate(placementAttendanceProvider);
    try {
      await ref.read(mentorPlacementsProvider.future);
    } catch (_) {}
  }

  LogState _stateOf(DailyReport r) =>
      logStateOfStatus(_local[r.id] ?? r.status);

  DateTime? _reviewedAtOf(DailyReport r) =>
      _localReviewed[r.id] ?? r.reviewedAt;

  // ------------------------------------------------------------ actions

  DateTime _now() => ref.read(mentorReportsClockProvider)();

  /// Reviews every pending report of [log] (one request per daily entry).
  /// Entries that succeed are marked locally even if a later one fails, and
  /// the providers are always refreshed so partial success is visible.
  Future<void> _review(
    WeekLog log, {
    required String decision,
    String? feedback,
    required String success,
  }) async {
    final pending = log.reports
        .where((r) => _stateOf(r) == LogState.pending)
        .toList();
    if (pending.isEmpty) return;
    setState(() => _busy.add(log.key));
    final outcome = await reviewReports(
      ref,
      pending,
      decision: decision,
      feedback: feedback,
    );
    if (mounted) {
      final now = _now();
      setState(() {
        _busy.remove(log.key);
        for (final id in outcome.done) {
          _local[id] = decision == 'accept' ? 'accepted' : 'rejected';
          _localReviewed[id] = now;
        }
      });
      ref.invalidate(mentorReportEntriesProvider);
      ref.invalidate(placementReportsProvider);
    }
    if (!mounted) return;
    showReviewOutcome(context, outcome, success: success);
  }

  Future<void> _approve(WeekLog log) => _review(
    log,
    decision: 'accept',
    success:
        '${log.studentName.split(' ').first}\'s week ${log.week} log is signed & approved.',
  );

  Future<void> _requestChanges(WeekLog log) async {
    if (!log.reports.any((r) => _stateOf(r) == LogState.pending)) return;
    final feedback = await promptText(
      context,
      title: 'Request changes',
      hint: 'Tell ${log.studentName.split(' ').first} what to fix in this log',
      confirm: 'Send back',
    );
    if (feedback == null || !mounted) return;
    await _review(
      log,
      decision: 'reject',
      feedback: feedback,
      success: 'Changes requested — the student has been notified.',
    );
  }

  Future<void> _export() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await requestReportsExport(context, ref);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _openCycles(List<ReportCycle> cycles, ReportCycle current) {
    showAppSheet<void>(
      context,
      builder: (ctx) => CycleSheet(
        cycles: cycles,
        current: current,
        now: _now(),
        onSelected: (c) {
          Navigator.pop(ctx);
          setState(() => _selected = c);
        },
      ),
    );
  }

  void _openLog(WeekLog log) {
    showAppSheet<void>(
      context,
      isScrollControlled: true,
      builder: (ctx) => WeekLogSheet(
        log: log,
        stateOf: _stateOf,
        onApprove: () {
          Navigator.pop(ctx);
          _approve(log);
        },
        onRequestChanges: () {
          Navigator.pop(ctx);
          _requestChanges(log);
        },
        onProfile: () {
          Navigator.pop(ctx);
          context.push(Routes.mentorStudent(log.placement.id));
        },
      ),
    );
  }

  void _scrollToLogs() {
    final ctx = _logsKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final data = buildReportsViewData(
      ref,
      selected: _selected,
      stateOf: _stateOf,
      reviewedAtOf: _reviewedAtOf,
    );
    final greeting = user == null ? 'Hello' : 'Hello, ${user.greetingName}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: kRpBrand,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Exact spec: the header row starts right at the SafeArea top
            // (Figma status bar 62, header y62).
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReportsTopSection(
                  greeting: greeting,
                  data: data,
                  exporting: _exporting,
                  onPickCycle: () => _openCycles(data.cycles, data.cycle),
                  onExport: _export,
                  onScrollToLogs: _scrollToLogs,
                ),
                if (!data.placementsAsync.hasValue)
                  ReportsPlacementsGate(data: data)
                else
                  ReportsContentSection(
                    data: data,
                    logsKey: _logsKey,
                    busy: _busy,
                    onApprove: _approve,
                    onView: _openLog,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

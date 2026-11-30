import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../../reports/domain/entities/daily_report.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../../sessions/presentation/providers/sessions_providers.dart';
import '../../../tasks/domain/entities/task_item.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';
import '../../di/placements_di.dart';
import '../../domain/entities/mentor_note.dart';
import '../../domain/entities/placement.dart';
import '../providers/placements_providers.dart';
import '../widgets/details_back_button.dart';
import '../widgets/student_action_buttons.dart';
import '../widgets/student_company_card.dart';
import '../widgets/student_details_header.dart';
import '../widgets/student_details_helpers.dart';
import '../widgets/student_details_tabs.dart';
import '../widgets/student_details_tokens.dart';
import '../widgets/student_list_tab.dart';
import '../widgets/student_overview_tab.dart';
import '../widgets/student_schedule_session.dart';
import '../widgets/student_report_tile.dart';
import '../widgets/student_session_tile.dart';
import '../widgets/student_task_tile.dart';

class StudentDetailsScreen extends ConsumerStatefulWidget {
  const StudentDetailsScreen({super.key, required this.placementId, this.now});

  final String placementId;

  /// Clock for "Week N", "Updated 2 days ago", "Today"... Defaults to
  /// [DateTime.now]; golden tests pin it.
  final DateTime Function()? now;

  @override
  ConsumerState<StudentDetailsScreen> createState() =>
      _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends ConsumerState<StudentDetailsScreen> {
  StudentDetailsTab _tab = StudentDetailsTab.overview;
  bool _submitting = false;
  num? _computedScore;

  String get _id => widget.placementId;

  void _back() {
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      Navigator.maybePop(context);
    } else if (router.canPop()) {
      context.pop();
    } else {
      context.go(Routes.mentorStudents);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(placementProvider(_id));
    ref.invalidate(placementAttendanceProvider(_id));
    ref.invalidate(placementSessionsProvider(_id));
    ref.invalidate(placementTasksProvider(_id));
    ref.invalidate(placementReportsProvider(_id));
    ref.invalidate(taskSubmissionsProvider);
    try {
      await ref.read(placementProvider(_id).future);
    } catch (_) {}
  }

  Future<void> _editNote(Placement p, MentorNote? note) async {
    final text = await promptText(
      context,
      title: 'Private mentor notes',
      hint: 'Only mentors can see these notes about ${p.student.name}.',
      confirm: 'Save',
      initial: note?.text ?? '',
      required: false,
      maxLines: 8,
    );
    if (text == null || !mounted) return;
    ref.read(mentorNotesProvider.notifier).save(_id, text);
    showMessage(context, 'Note saved');
  }

  Future<void> _scheduleSession(Placement p) =>
      scheduleStudentSession(context, ref, p, now: widget.now ?? DateTime.now);

  Future<void> _submitEvaluation(Placement p) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Submit evaluation',
      message:
          'Compute ${p.student.name}\'s evaluation from attendance, tasks and reports, '
          'and send it for approval?',
      confirm: 'Submit',
    );
    if (!confirmed || !mounted) return;
    setState(() => _submitting = true);
    await runAction(context, () async {
      final score = await ref.read(computeEvaluationProvider)(p.id);
      if (score != null && mounted) setState(() => _computedScore = score);
    }, success: 'Evaluation submitted');
    if (!mounted) return;
    setState(() => _submitting = false);
    ref.invalidate(placementProvider(_id));
  }

  @override
  Widget build(BuildContext context) {
    final placement = ref.watch(placementProvider(_id));
    final scaffold = Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: sdPrimary,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            // The back button (40x40 hit area, arrow at 12..28) overlaps the
            // header's top, as in the design (header starts at the arrow's
            // bottom). It sits in a Stack that wraps the whole page so the
            // full hit area is inside the Stack's bounds.
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 28),
                    AsyncView<Placement>(
                      value: placement,
                      onRetry: () => ref.invalidate(placementProvider(_id)),
                      data: _content,
                    ),
                  ],
                ),
                PositionedDirectional(
                  start: 4,
                  top: 0,
                  child: DetailsBackButton(onTap: _back),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return DetailsClock(now: widget.now ?? DateTime.now, child: scaffold);
  }

  Widget _content(Placement p) {
    final sessions = ref.watch(placementSessionsProvider(_id));
    final tasks = ref.watch(placementTasksProvider(_id));
    final reports = ref.watch(placementReportsProvider(_id));
    String count(AsyncValue<List<Object>> v) =>
        v.hasValue ? '${v.requireValue.length}' : '–';

    final Widget body = switch (_tab) {
      StudentDetailsTab.overview => StudentOverviewTab(
        placement: p,
        computedScore: _computedScore,
        onEditNote: (note) => _editNote(p, note),
      ),
      StudentDetailsTab.sessions => StudentListTab<TrainingSession>(
        value: sessions,
        onRetry: () => ref.invalidate(placementSessionsProvider(_id)),
        empty: 'No sessions with this student yet.',
        emptyIcon: const FigmaIcon(
          '$sdAssets/calendar.svg',
          width: 37.33,
          height: 40,
          color: AppColors.primaryA50,
        ),
        item: (s) => StudentSessionTile(session: s),
      ),
      StudentDetailsTab.tasks => StudentListTab<TaskItem>(
        value: tasks,
        onRetry: () => ref.invalidate(placementTasksProvider(_id)),
        empty: 'No tasks assigned yet.',
        emptyIcon: const Icon(
          Icons.assignment_outlined,
          size: 40,
          color: AppColors.primaryA50,
        ),
        item: (t) => StudentTaskTile(task: t),
      ),
      StudentDetailsTab.reports => StudentListTab<DailyReport>(
        value: reports,
        onRetry: () => ref.invalidate(placementReportsProvider(_id)),
        empty: 'No reports submitted yet.',
        emptyIcon: const Icon(
          Icons.description_outlined,
          size: 40,
          color: AppColors.primaryA50,
        ),
        item: (r) => StudentReportTile(report: r),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentDetailsHeader(placement: p),
        const SizedBox(height: sdGap),
        StudentCompanyCard(placement: p),
        const SizedBox(height: sdGap),
        StudentDetailsTabs(
          selected: _tab,
          labels: {
            StudentDetailsTab.overview: 'Overview',
            StudentDetailsTab.sessions: 'Sessions\n(${count(sessions)})',
            StudentDetailsTab.tasks: 'Tasks\n(${count(tasks)})',
            StudentDetailsTab.reports: 'Reports\n(${count(reports)})',
          },
          onSelect: (t) => setState(() => _tab = t),
        ),
        const SizedBox(height: sdGap),
        body,
        const SizedBox(height: sdGap),
        StudentActionButtons(
          submitting: _submitting,
          onSession: () => _scheduleSession(p),
          onEvaluate: () => _submitEvaluation(p),
        ),
      ],
    );
  }
}

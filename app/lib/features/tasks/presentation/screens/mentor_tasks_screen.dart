import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../chat/di/chat_di.dart';
import '../../../placements/presentation/providers/placements_providers.dart';
import '../../di/tasks_di.dart';
import '../../domain/entities/mentor_task_entry.dart';
import '../providers/tasks_providers.dart';

import '../widgets/create_assignment_sheet.dart';
import '../widgets/mentor_task_card.dart';
import '../widgets/mentor_tasks_common.dart';
import '../widgets/mentor_tasks_header.dart';
import '../widgets/mentor_tasks_tabs.dart';
import '../widgets/task_assign_card.dart';
import '../widgets/task_grade_dialog.dart';
import '../widgets/task_review_sheet.dart';

export '../widgets/mentor_tasks_common.dart' show mentorTasksNow;

/// Mentor "Tasks" tab (Figma 76:8666).
class MentorTasksScreen extends ConsumerStatefulWidget {
  const MentorTasksScreen({super.key});

  @override
  ConsumerState<MentorTasksScreen> createState() => _MentorTasksScreenState();
}

class _MentorTasksScreenState extends ConsumerState<MentorTasksScreen> {
  TasksTab _tab = TasksTab.pending;

  Future<void> _refresh() async {
    ref.invalidate(mentorPlacementsProvider);
    ref.invalidate(mentorTaskEntriesProvider);
    try {
      await ref.read(mentorTaskEntriesProvider.future);
    } catch (e) {
      // Once data is loaded the old list stays on screen, so say it failed.
      if (mounted) showError(context, e);
    }
  }

  void _invalidate(MentorTaskEntry? e) {
    ref.invalidate(mentorTaskEntriesProvider);
    if (e != null) {
      ref.invalidate(taskSubmissionsProvider(e.task.id));
      ref.invalidate(placementTasksProvider(e.placement.id));
    }
  }

  List<MentorTaskEntry> _visible(List<MentorTaskEntry> all) {
    final list = all.where((e) => tasksTabOf(e) == _tab).toList();
    DateTime sub(MentorTaskEntry e) => e.latest?.submittedAt ?? DateTime(0);
    switch (_tab) {
      case TasksTab.pending:
      case TasksTab.approved:
        list.sort((a, b) => sub(b).compareTo(sub(a)));
      case TasksTab.assigned:
        // Overdue first (most overdue on top), then by nearest due date.
        list.sort(
          (a, b) => (a.task.dueDate ?? DateTime(9999)).compareTo(
            b.task.dueDate ?? DateTime(9999),
          ),
        );
    }
    return list;
  }

  // ------------------------------------------------------------- actions

  Future<void> _openReview(MentorTaskEntry e) async {
    final action = await showModalBottomSheet<ReviewAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => TaskReviewSheet(entry: e),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case ReviewAction.approve:
        await _approve(e);
      case ReviewAction.revision:
        await _requestRevision(e);
      case ReviewAction.remind:
        await _remind(e);
    }
  }

  Future<void> _approve(MentorTaskEntry e) async {
    final sub = e.latest;
    if (sub == null) return;
    final result = await showDialog<(num, String)>(
      context: context,
      builder: (_) => TaskGradeDialog(
        maxScore: e.task.maxScore,
        studentName: e.placement.student.name,
      ),
    );
    if (!mounted || result == null) return;
    final ok = await runAction(
      context,
      () => ref.read(gradeSubmissionProvider)(
        sub.id,
        score: result.$1,
        feedback: result.$2,
      ),
      success:
          'Graded ${mtNum(result.$1)}/${mtNum(e.task.maxScore)} — ${e.placement.student.name}',
    );
    if (ok) _invalidate(e);
  }

  String _studentUserId(MentorTaskEntry e) {
    final id = e.placement.student.userId ?? e.latest?.student.userId;
    if (id == null || id.isEmpty) {
      throw AppException("This student doesn't have a messaging account yet.");
    }
    return id;
  }

  Future<void> _message(
    MentorTaskEntry e, {
    required String subject,
    required String body,
  }) async {
    final createThread = ref.read(createThreadProvider);
    final sendMessage = ref.read(sendMessageProvider);
    final thread = await createThread(
      participantIds: [_studentUserId(e)],
      subject: subject,
    );
    await sendMessage(thread.id, body);
  }

  Future<void> _requestRevision(MentorTaskEntry e) async {
    final feedback = await promptText(
      context,
      title: 'Request revision',
      hint: 'What should ${e.placement.student.name.split(' ').first} change?',
      confirm: 'Send',
    );
    if (!mounted || feedback == null || feedback.isEmpty) return;
    // No revision endpoint in the API — the request goes to the student as a
    // chat message.
    await runAction(
      context,
      () => _message(
        e,
        subject: 'Revision requested: ${e.task.title}',
        body: 'Revision requested for "${e.task.title}":\n$feedback',
      ),
      success: 'Revision requested',
    );
  }

  Future<void> _remind(MentorTaskEntry e) async {
    final due = e.task.dueDate;
    final when = due == null
        ? 'due soon'
        : (mtIsOverdue(e.task)
              ? 'was due ${mtDeadlineLong(due)}'
              : 'is due ${mtDeadlineLong(due)}');
    await runAction(
      context,
      () => _message(
        e,
        subject: 'Reminder: ${e.task.title}',
        body:
            'Friendly reminder: "${e.task.title}" $when. Please submit it as soon as you can.',
      ),
      success: 'Reminder sent to ${e.placement.student.name}',
    );
  }

  Future<void> _createAssignment() async {
    final created = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const CreateAssignmentSheet(),
    );
    if (!mounted || created == null || created == 0) return;
    ref.invalidate(mentorTaskEntriesProvider);
    setState(() => _tab = TasksTab.assigned);
    showMessage(
      context,
      'Task assigned to $created student${created == 1 ? '' : 's'}',
    );
  }

  // ------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final entriesAsync = ref.watch(mentorTaskEntriesProvider);
    final entries = entriesAsync.value;

    final greeting = user == null ? 'Hello' : 'Hello, ${user.greetingName}';
    int count(TasksTab t) =>
        entries?.where((e) => tasksTabOf(e) == t).length ?? 0;

    final Widget list;
    if (entries == null) {
      list = AsyncView<List<MentorTaskEntry>>(
        value: entriesAsync,
        compact: true,
        onRetry: () => ref.invalidate(mentorTaskEntriesProvider),
        data: (_) => const SizedBox.shrink(),
      );
    } else {
      final visible = _visible(entries);
      if (visible.isEmpty) {
        list = EmptyState(
          compact: false,
          icon: switch (_tab) {
            TasksTab.pending => Icons.rate_review_outlined,
            TasksTab.assigned => Icons.assignment_outlined,
            TasksTab.approved => Icons.verified_outlined,
          },
          message: entries.isEmpty
              ? 'No tasks yet.\nAssign one to your students below.'
              : switch (_tab) {
                  TasksTab.pending =>
                    'No submissions are waiting for your review.',
                  TasksTab.assigned =>
                    'No open tasks. Every assigned task has a submission.',
                  TasksTab.approved => 'No graded submissions yet.',
                },
        );
      } else {
        list = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                MentorTaskCard(
                  entry: visible[i],
                  tab: _tab,
                  onReview: () => _openReview(visible[i]),
                  onApprove: () => _approve(visible[i]),
                  onRevision: () => _requestRevision(visible[i]),
                  onRemind: () => _remind(visible[i]),
                ),
              ],
            ],
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MentorTasksHeader(
                  greeting: greeting,
                  onBell: () => context.push(Routes.notifications),
                ),
                const SizedBox(height: 16),
                const MentorTasksBanner(),
                const SizedBox(height: 12),
                MentorTasksTabs(
                  selected: _tab,
                  counts: entries == null
                      ? null
                      : {for (final t in TasksTab.values) t: count(t)},
                  onSelect: (t) => setState(() => _tab = t),
                ),
                const SizedBox(height: 12),
                list,
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TaskAssignCard(onCreate: _createAssignment),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

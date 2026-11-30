import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../../tasks/domain/entities/task_item.dart';
import '../../../tasks/domain/entities/task_submission.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';
import 'student_details_tokens.dart';
import 'student_details_helpers.dart';
import 'student_tile_shell.dart';
import 'task_submission_sheet.dart';

class StudentTaskTile extends ConsumerWidget {
  const StudentTaskTile({super.key, required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = task;
    final subs =
        ref.watch(taskSubmissionsProvider(t.id)).value ??
        const <TaskSubmission>[];
    final latest = subs.isEmpty
        ? null
        : (subs.toList()..sort(
                (a, b) => (b.submittedAt ?? DateTime(0)).compareTo(
                  a.submittedAt ?? DateTime(0),
                ),
              ))
              .first;
    final (String label, Color bg, Color fg) = latest == null
        ? (t.dueDate != null && t.dueDate!.isBefore(DetailsClock.of(context))
              ? ('Missing', sdErrorContainer, sdError)
              : ('Open', sdSurfaceHigh, sdOnSurfaceVariant))
        : switch (latest.state) {
            SubmissionState.approved => (
              latest.score == null
                  ? 'Approved'
                  : '${sdNum(latest.score!)} / ${sdNum(t.maxScore)}',
              const Color(0xFFD6F2E4),
              sdSuccess,
            ),
            SubmissionState.revisionRequested => (
              'Revision',
              sdErrorContainer,
              sdError,
            ),
            _ => ('To review', sdPrimaryContainer, sdPrimary),
          };
    final due = t.dueDate == null
        ? 'No due date'
        : 'Due ${Fmt.date(t.dueDate)}';
    return StudentTileShell(
      icon: latest?.state == SubmissionState.approved
          ? const FigmaIcon('$sdAssets/task_done.svg', width: 20, height: 20)
          : const Icon(Icons.assignment_outlined, size: 20, color: sdPrimary),
      chipLabel: label,
      chipBg: bg,
      chipFg: fg,
      onTap: () => showSubmissionSheet(context, t, latest),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.title,
            style: sdText(14, FontWeight.w600, sdOnSurface, height: 20 / 14),
          ),
          Text(
            '$due • ${sdNum(t.maxScore)} pts',
            style: sdText(12, FontWeight.w400, sdSecondary, height: 16 / 12),
          ),
        ],
      ),
    );
  }
}

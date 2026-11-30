import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/feedback.dart';
import '../../domain/entities/mentor_task_entry.dart';
import '../../domain/entities/task_submission.dart';
import 'mentor_tasks_common.dart';
import 'task_card_sections.dart';
import 'mentor_task_card.dart';

enum ReviewAction { approve, revision, remind }

class TaskReviewSheet extends StatelessWidget {
  const TaskReviewSheet({super.key, required this.entry});

  final MentorTaskEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final t = e.task;
    final latest = e.latest;
    final history = e.submissions.toList()
      ..sort(
        (a, b) => (b.submittedAt ?? DateTime(0)).compareTo(
          a.submittedAt ?? DateTime(0),
        ),
      );
    final pending = latest?.state == SubmissionState.pendingReview;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final subtitle = [
      e.placement.companyName.isEmpty
          ? (latest?.companyName ?? '')
          : e.placement.companyName,
      ?mtCityOf(e.placement),
    ].where((s) => s.isNotEmpty).join(' • ');

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TaskGrabber(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      TaskStudentAvatar(placement: e.placement),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.placement.student.name,
                              style: mtText(
                                16,
                                FontWeight.w600,
                                mtOnSurface,
                                lh: 22,
                              ),
                            ),
                            if (subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                style: mtText(
                                  12,
                                  FontWeight.w400,
                                  mtOnSurfaceVariant,
                                  lh: 16,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TaskTitleRow(task: t, color: mtPrimary, iconColor: mtPrimary),
                  if (t.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      t.description,
                      style: mtText(
                        13,
                        FontWeight.w400,
                        mtOnSurfaceVariant,
                        lh: 18,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (t.dueDate != null)
                        TaskPill(
                          'Due ${DateFormat('MMM d, h:mm a').format(t.dueDate!)}',
                        ),
                      TaskPill('Max score ${mtNum(t.maxScore)}'),
                      if (t.weight != null)
                        TaskPill('Weight ${mtNum(t.weight!)}%'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Submission',
                    style: mtText(14, FontWeight.w600, mtOnSurface, lh: 20),
                  ),
                  const SizedBox(height: 8),
                  if (latest == null)
                    Text(
                      'The student has not submitted this task yet.',
                      style: mtText(
                        13,
                        FontWeight.w400,
                        mtOnSurfaceVariant,
                        lh: 18,
                      ),
                    )
                  else
                    TaskSubmissionValue(submission: latest),
                  if (history.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Feedback history',
                      style: mtText(14, FontWeight.w600, mtOnSurface, lh: 20),
                    ),
                    const SizedBox(height: 8),
                    for (final s in history)
                      TaskHistoryRow(submission: s, maxScore: t.maxScore),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: pending
                  ? Row(
                      children: [
                        Expanded(
                          child: TaskActionButton.revision(
                            onTap: () =>
                                Navigator.pop(context, ReviewAction.revision),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TaskActionButton.approve(
                            onTap: () =>
                                Navigator.pop(context, ReviewAction.approve),
                          ),
                        ),
                      ],
                    )
                  : latest == null ||
                        latest.state == SubmissionState.revisionRequested
                  ? TaskReminderButton(
                      onTap: () => Navigator.pop(context, ReviewAction.remind),
                    )
                  : TaskReviewButton(
                      onTap: () => Navigator.pop(context),
                      label: 'Close',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class TaskSubmissionValue extends StatelessWidget {
  const TaskSubmissionValue({super.key, required this.submission});

  final TaskSubmission submission;

  @override
  Widget build(BuildContext context) {
    final value = submission.value.trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: mtSurfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${submission.kind.isEmpty ? 'Submission' : submission.kind[0].toUpperCase() + submission.kind.substring(1)}'
                  ' · ${mtSubmittedLabel(submission.submittedAt)}',
                  style: mtText(11, FontWeight.w500, mtMuted, lh: 16),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value.isEmpty ? '(empty)' : value,
                  style: mtText(
                    13,
                    FontWeight.w400,
                    value.startsWith('http') ? mtPrimaryBright : mtOnSurface,
                    lh: 18,
                  ),
                ),
              ],
            ),
          ),
          if (value.isNotEmpty)
            IconButton(
              tooltip: 'Copy',
              icon: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: mtOnSurfaceVariant,
              ),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: value));
                if (context.mounted)
                  showMessage(context, 'Copied to clipboard');
              },
            ),
        ],
      ),
    );
  }
}

class TaskHistoryRow extends StatelessWidget {
  const TaskHistoryRow({
    super.key,
    required this.submission,
    required this.maxScore,
  });

  final TaskSubmission submission;
  final num maxScore;

  @override
  Widget build(BuildContext context) {
    final s = submission;
    final (label, color) = switch (s.state) {
      SubmissionState.approved => (
        s.score == null
            ? 'Approved'
            : 'Graded ${mtNum(s.score!)}/${mtNum(maxScore)}',
        mtPrimary,
      ),
      SubmissionState.revisionRequested => ('Revision requested', mtError),
      _ => ('Awaiting review', mtPrimaryBright),
    };
    final fb = (s.feedback ?? '').trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: mtText(12, FontWeight.w600, color, lh: 18),
                      ),
                      TextSpan(
                        text: s.submittedAt == null
                            ? ''
                            : '  ·  ${DateFormat('MMM d, h:mm a').format(s.submittedAt!)}',
                        style: mtText(12, FontWeight.w400, mtMuted, lh: 18),
                      ),
                    ],
                  ),
                ),
                Text(
                  fb.isEmpty ? 'No feedback yet.' : fb,
                  style: mtText(
                    13,
                    FontWeight.w400,
                    fb.isEmpty ? mtMuted : mtOnSurfaceVariant,
                    lh: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

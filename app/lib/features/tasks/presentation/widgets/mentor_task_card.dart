import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../../placements/domain/entities/placement.dart';
import '../../domain/entities/mentor_task_entry.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';
import 'mentor_tasks_common.dart';
import 'task_card_sections.dart';

class MentorTaskCard extends StatelessWidget {
  const MentorTaskCard({
    super.key,
    required this.entry,
    required this.tab,
    required this.onReview,
    required this.onApprove,
    required this.onRevision,
    required this.onRemind,
  });

  final MentorTaskEntry entry;
  final TasksTab tab;
  final VoidCallback onReview;
  final VoidCallback onApprove;
  final VoidCallback onRevision;
  final VoidCallback onRemind;

  /// Resubmissions (the student already got feedback once) get the
  /// "Request Revision" variant of the card, as in the design's second card.
  bool get _isResubmission => entry.submissions.length > 1;

  @override
  Widget build(BuildContext context) {
    final p = entry.placement;
    final t = entry.task;
    final sub = entry.latest;
    final accent = (tab == TasksTab.pending && !_isResubmission)
        ? mtPrimary
        : mtPrimaryBright;
    final city = mtCityOf(p);
    final company = [
      p.companyName.isEmpty ? (sub?.companyName ?? '') : p.companyName,
      ?city,
    ].where((s) => s.isNotEmpty).join(' • ');
    final overdue = tab == TasksTab.assigned && mtIsOverdue(t);

    final Widget badge = switch (tab) {
      TasksTab.pending => TaskBadge(text: mtSubmittedLabel(sub?.submittedAt)),
      TasksTab.approved => TaskBadge(
        text: sub?.score == null
            ? 'Approved'
            : 'Graded ${mtNum(sub!.score!)}/${mtNum(t.maxScore)}',
      ),
      TasksTab.assigned =>
        overdue
            ? TaskBadge.overdue(mtOverdueDays(t.dueDate!))
            : TaskBadge(
                text: t.dueDate == null
                    ? 'Assigned'
                    : 'Due ${DateFormat('MMM d').format(t.dueDate!)}',
              ),
    };

    final Widget box;
    final Widget actions;
    switch (tab) {
      case TasksTab.pending:
        box = TaskSubmissionBox(task: t, accent: accent, submission: sub);
        actions = Row(
          children: [
            Expanded(child: TaskReviewButton(onTap: onReview)),
            const SizedBox(width: 8),
            Expanded(
              child: _isResubmission
                  ? TaskActionButton.revision(onTap: onRevision)
                  : TaskActionButton.approve(onTap: onApprove),
            ),
          ],
        );
      case TasksTab.approved:
        box = TaskSubmissionBox(
          task: t,
          accent: accent,
          submission: sub,
          showFeedback: true,
        );
        actions = TaskReviewButton(onTap: onReview, label: 'View Submission');
      case TasksTab.assigned:
        box = TaskAssignedBox(
          task: t,
          overdue: overdue,
          revision: sub?.state == SubmissionState.revisionRequested,
        );
        actions = TaskReminderButton(onTap: onRemind);
    }

    return GestureDetector(
      onTap: onReview,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: mtCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, c) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        TaskStudentAvatar(placement: p),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.student.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: mtText(
                                  14,
                                  FontWeight.w600,
                                  mtOnSurface,
                                  lh: 17.5,
                                ),
                              ),
                              if (company.isNotEmpty)
                                Row(
                                  children: [
                                    FigmaIcon(
                                      accent == mtPrimary
                                          ? '$kMtAssets/company.svg'
                                          : '$kMtAssets/company_bright.svg',
                                      width: 10.8,
                                      height: 9.8,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        company,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: mtText(
                                          11,
                                          FontWeight.w500,
                                          mtOnSurfaceVariant,
                                          lh: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  // A long badge must not starve the name / company column.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: c.maxWidth * 0.5),
                    child: badge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            box,
            SizedBox(height: tab == TasksTab.assigned ? 8 : 12),
            actions,
          ],
        ),
      ),
    );
  }
}

class TaskStudentAvatar extends StatelessWidget {
  const TaskStudentAvatar({super.key, required this.placement});

  final Placement placement;

  @override
  Widget build(BuildContext context) {
    final url = placement.student.avatarUrl;
    final fallback = Image.asset(
      mtAvatarFor(placement),
      width: 40,
      height: 40,
      fit: BoxFit.cover,
    );
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: mtSurface, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: url != null && url.startsWith('http')
          ? Image.network(
              url,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }
}

class TaskBadge extends StatelessWidget {
  const TaskBadge({
    super.key,
    required this.text,
    this.color = mtSecondaryContainer,
    this.textColor = mtMuted,
    this.strong = false,
    this.icon = false,
  });

  factory TaskBadge.overdue(int days) => TaskBadge(
    text: days <= 0
        ? 'Overdue today'
        : 'Overdue $days day${days == 1 ? '' : 's'}',
    color: mtErrorContainer,
    textColor: mtOnErrorContainer,
    strong: true,
    icon: true,
  );

  final String text;
  final Color color;
  final Color textColor;
  final bool strong;
  final bool icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon) ...[
          FigmaIcon(
            '$kMtAssets/warning.svg',
            width: 12.8,
            height: 11.1,
            color: textColor,
          ),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mtText(
              11,
              strong ? FontWeight.w600 : FontWeight.w500,
              textColor,
              lh: 14,
            ),
          ),
        ),
      ],
    ),
  );
}

class TaskTitleRow extends StatelessWidget {
  const TaskTitleRow({
    super.key,
    required this.task,
    required this.color,
    required this.iconColor,
  });

  final TaskItem task;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    // Unrecognised task types reuse the code glyph, tinted to the title colour.
    final icon = mtTaskIcon(task) ?? ('$kMtAssets/task_code.svg', 12.0, 12.0);
    return Row(
      children: [
        FigmaIcon(icon.$1, width: icon.$2, height: icon.$3, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            task.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mtText(12, FontWeight.w600, color, lh: 16),
          ),
        ),
      ],
    );
  }
}

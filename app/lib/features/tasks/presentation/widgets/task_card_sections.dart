import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';
import 'mentor_tasks_common.dart';
import 'mentor_task_card.dart';

/// Task title + the submitted value (pending / approved cards).
class TaskSubmissionBox extends StatelessWidget {
  const TaskSubmissionBox({
    super.key,
    required this.task,
    required this.accent,
    required this.submission,
    this.showFeedback = false,
  });

  final TaskItem task;
  final Color accent;
  final TaskSubmission? submission;
  final bool showFeedback;

  @override
  Widget build(BuildContext context) {
    final s = submission;
    final value = (s?.value ?? '').trim();
    final isLink =
        s != null &&
        (s.kind.toLowerCase().contains('link') || value.startsWith('http'));
    final feedback = (s?.feedback ?? '').trim();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mtSurfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TaskTitleRow(task: task, color: accent, iconColor: accent),
          const SizedBox(height: 4),
          if (value.isEmpty)
            Text(
              task.description.isEmpty
                  ? 'No details attached.'
                  : task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: mtText(13, FontWeight.w400, mtOnSurfaceVariant, lh: 18),
            )
          else if (isLink)
            Row(
              children: [
                const Icon(Icons.link, size: 14, color: mtPrimaryBright),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mtText(13, FontWeight.w400, mtPrimaryBright, lh: 18)
                        .copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: mtPrimaryBright,
                        ),
                  ),
                ),
              ],
            )
          else
            Text(
              '“$value”',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: mtText(13, FontWeight.w400, mtOnSurfaceVariant, lh: 18),
            ),
          if (showFeedback && feedback.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Feedback: $feedback',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: mtText(11, FontWeight.w400, mtMuted, lh: 16),
            ),
          ],
        ],
      ),
    );
  }
}

/// Task title, description and deadline (assigned / overdue cards).
class TaskAssignedBox extends StatelessWidget {
  const TaskAssignedBox({
    super.key,
    required this.task,
    required this.overdue,
    required this.revision,
  });

  final TaskItem task;
  final bool overdue;
  final bool revision;

  @override
  Widget build(BuildContext context) {
    final due = task.dueDate;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mtSurfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TaskTitleRow(task: task, color: mtOnSurface, iconColor: mtIconMuted),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              task.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: mtText(13, FontWeight.w400, mtOnSurfaceVariant, lh: 18),
            ),
          ],
          if (revision) ...[
            const SizedBox(height: 4),
            Text(
              'Revision requested — awaiting resubmission',
              style: mtText(11, FontWeight.w600, mtPrimaryBright, lh: 16),
            ),
          ],
          if (due != null) ...[
            // Design: pad-top 4 + box gap 4 below the description.
            SizedBox(height: task.description.isNotEmpty || revision ? 8 : 4),
            Row(
              children: [
                FigmaIcon(
                  '$kMtAssets/clock.svg',
                  width: 12.5,
                  height: 12.5,
                  color: overdue ? mtError : mtIconMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    overdue
                        ? 'Target deadline was ${mtDeadlineLong(due)}'
                        : 'Due ${mtDeadlineLong(due)}',
                    style: mtText(11, FontWeight.w500, mtMuted, lh: 14),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// =================================================================== Buttons

class TaskReviewButton extends StatelessWidget {
  const TaskReviewButton({
    super.key,
    required this.onTap,
    this.label = 'Review',
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => TaskTap(
    color: mtSurfaceHigh,
    height: 40,
    onTap: onTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const FigmaIcon('$kMtAssets/eye.svg', width: 16.5, height: 11.3),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mtText(14, FontWeight.w600, mtOnSurface, lh: 20),
          ),
        ),
      ],
    ),
  );
}

class TaskActionButton extends StatelessWidget {
  const TaskActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.iconWidth,
    required this.iconHeight,
    required this.textColor,
    required this.color,
    required this.leftPad,
    required this.rightPad,
    required this.onTap,
    required this.shadow,
  });

  const TaskActionButton.approve({Key? key, required VoidCallback onTap})
    : this(
        key: key,
        label: 'Approve & Grade',
        icon: '$kMtAssets/verified.svg',
        iconWidth: 16.5,
        iconHeight: 15.8,
        textColor: Colors.white,
        color: mtPrimary,
        leftPad: 12.8,
        rightPad: 12.7,
        shadow: true,
        onTap: onTap,
      );

  const TaskActionButton.revision({Key? key, required VoidCallback onTap})
    : this(
        key: key,
        label: 'Request Revision',
        icon: '$kMtAssets/revision.svg',
        iconWidth: 13.5,
        iconHeight: 15.8,
        textColor: mtOnSurfaceVariant,
        color: mtSurface,
        leftPad: 14.3,
        rightPad: 14.2,
        shadow: false,
        onTap: onTap,
      );

  final String label;
  final String icon;
  final double iconWidth;
  final double iconHeight;
  final Color textColor;
  final Color color;
  final double leftPad;

  /// Chosen so the label centre lands where the design's hug layout puts it.
  final double rightPad;
  final bool shadow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TaskTap(
    color: color,
    height: 40,
    shadow: shadow,
    onTap: onTap,
    child: Padding(
      padding: EdgeInsetsDirectional.only(start: leftPad, end: rightPad),
      child: Row(
        children: [
          FigmaIcon(icon, width: iconWidth, height: iconHeight),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: mtText(14, FontWeight.w600, textColor, lh: 20),
            ),
          ),
        ],
      ),
    ),
  );
}

class TaskReminderButton extends StatelessWidget {
  const TaskReminderButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TaskTap(
    color: mtSecondaryContainer,
    height: 44,
    onTap: onTap,
    // Design padding 4/16/0/16: the content sits 2px below centre.
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const FigmaIcon(
            '$kMtAssets/notifications_active.svg',
            width: 15,
            height: 15,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Send Friendly Reminder',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: mtText(
                14,
                FontWeight.w600,
                mtOnSecondaryContainer,
                lh: 20,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

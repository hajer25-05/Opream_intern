import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../tasks/domain/entities/task_item.dart';
import '../../../tasks/domain/entities/task_submission.dart';
import 'student_details_tokens.dart';

/// Task / submission detail sheet (not designed): title, grade, feedback, link.
void showSubmissionSheet(
  BuildContext context,
  TaskItem task,
  TaskSubmission? s,
) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: sdText(18, FontWeight.w700, sdOnSurface)),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                task.description,
                style: sdText(14, FontWeight.w400, sdSecondary, height: 1.4),
              ),
            ],
            const SizedBox(height: 12),
            _kv('Due', task.dueDate == null ? '–' : Fmt.date(task.dueDate)),
            _kv('Max score', sdNum(task.maxScore)),
            if (s == null)
              _kv('Submission', 'Not submitted yet')
            else ...[
              _kv(
                'Submitted',
                s.submittedAt == null
                    ? '–'
                    : '${Fmt.date(s.submittedAt)} ${Fmt.timeShort(s.submittedAt)}',
              ),
              _kv(
                'Grade',
                s.score == null
                    ? 'Awaiting review'
                    : '${sdNum(s.score!)} / ${sdNum(task.maxScore)}',
              ),
              if (s.value.isNotEmpty)
                _kv(s.kind == 'link' ? 'Link' : 'Submission', s.value),
              if ((s.feedback ?? '').isNotEmpty) _kv('Feedback', s.feedback!),
            ],
          ],
        ),
      ),
    ),
  );
}

Widget _kv(String k, String v) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 96,
        child: Text(k, style: sdText(13, FontWeight.w500, sdOutline)),
      ),
      Expanded(
        child: SelectableText(
          v,
          style: sdText(13, FontWeight.w500, sdOnSurface, height: 1.4),
        ),
      ),
    ],
  ),
);

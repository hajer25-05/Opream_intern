import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/mentor_note.dart';
import 'student_details_tokens.dart';
import '../providers/student_details_providers.dart';
import 'student_details_helpers.dart';
import 'task_submission_sheet.dart';

class StudentNotesCard extends StatelessWidget {
  const StudentNotesCard({
    super.key,
    required this.note,
    required this.graded,
    required this.onEdit,
  });

  final MentorNote? note;
  final GradedSubmission? graded;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final hasNote = note != null && note!.text.trim().isNotEmpty;
    final editLabel = hasNote ? 'Edit notes' : 'Add notes';
    // The 48x48 edit hit area sits at the card's top-end corner (covering the
    // card padding), centred near the pencil, so the visual header row keeps
    // its exact 27.5 height.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        children: [
          _card(context, hasNote),
          PositionedDirectional(
            top: 3,
            end: 3,
            width: 48,
            height: 48,
            child: Tooltip(
              message: editLabel,
              child: Semantics(
                button: true,
                label: editLabel,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkResponse(
                    onTap: onEdit,
                    radius: 20,
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, bool hasNote) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: sdCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const FigmaIcon('$sdAssets/notes.svg'),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Private Mentor Notes',
                  style: sdText(
                    16,
                    FontWeight.w600,
                    sdOnSurface,
                    height: 22 / 16,
                  ),
                ),
              ),
              // Figma: 21.5 x 27.5 button, padding 4/4/10/4 (exact.md §7).
              // Visual only; the tap target is the 48x48 overlay below.
              const SizedBox(
                width: 21.5,
                height: 27.5,
                child: Padding(
                  // 14x14 export of the 13.5 node: start-anchored at 4.
                  padding: EdgeInsetsDirectional.only(top: 4, end: 3.5),
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: FigmaIcon('$sdAssets/edit_pencil.svg'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: hasNote ? null : onEdit,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 11.125, 12, 12),
              decoration: const BoxDecoration(
                color: sdSurfaceLow,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    hasNote
                        ? '“${note!.text.trim()}”'
                        : 'No private notes yet. Tap the pencil to add one.',
                    style: sdText(
                      14,
                      FontWeight.w400,
                      hasNote ? sdOnSurface : sdOutline,
                      height: 22.8 / 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Wraps onto two lines on narrow widths instead of truncating.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        hasNote
                            ? 'Updated ${agoLabel(note!.updatedAt, DetailsClock.of(context))}'
                            : 'Only visible to you',
                        style: sdText(
                          11,
                          FontWeight.w500,
                          sdOutline,
                          height: 14 / 11,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FigmaIcon('$sdAssets/lock.svg'),
                          const SizedBox(width: 4),
                          Text(
                            'Confidential to Mentors',
                            style: sdText(
                              11,
                              FontWeight.w500,
                              sdOnSurfaceVariant,
                              height: 14 / 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (graded != null) ...[
            const SizedBox(height: 12),
            _GradedRow(graded: graded!),
          ],
        ],
      ),
    );
  }
}

class _GradedRow extends StatelessWidget {
  const _GradedRow({required this.graded});

  final GradedSubmission graded;

  @override
  Widget build(BuildContext context) {
    final s = graded.submission;
    final title = graded.task.title.isNotEmpty
        ? graded.task.title
        : s.taskTitle;
    final when = s.submittedAt == null
        ? ''
        : ' • Submitted ${DateFormat('MMM d').format(s.submittedAt!)}';
    return Material(
      color: sdSurfaceLowest,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        onTap: () => showSubmissionSheet(context, graded.task, s),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              const FigmaIcon('$sdAssets/task_done.svg'),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: sdText(
                        14,
                        FontWeight.w600,
                        sdOnSurface,
                        height: 20 / 14,
                      ),
                    ),
                    Text(
                      'Graded: ${sdNum(s.score!)} / ${sdNum(graded.task.maxScore)}$when',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: sdText(
                        11,
                        FontWeight.w500,
                        sdSecondary,
                        height: 14 / 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const FigmaIcon('$sdAssets/chevron_right.svg'),
            ],
          ),
        ),
      ),
    );
  }
}

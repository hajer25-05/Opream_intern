import '../../../placements/domain/entities/placement.dart';
import 'task_item.dart';
import 'task_submission.dart';

/// A task together with its placement and submissions, for the mentor's
/// Tasks tab.
class MentorTaskEntry {
  MentorTaskEntry({
    required this.task,
    required this.placement,
    required this.submissions,
  });

  final TaskItem task;
  final Placement placement;
  final List<TaskSubmission> submissions;

  TaskSubmission? get latest => submissions.isEmpty
      ? null
      : (submissions.toList()..sort(
              (a, b) => (b.submittedAt ?? DateTime(0)).compareTo(
                a.submittedAt ?? DateTime(0),
              ),
            ))
            .first;
}

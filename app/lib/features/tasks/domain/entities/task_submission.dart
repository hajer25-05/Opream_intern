import '../../../placements/domain/entities/student_ref.dart';

enum SubmissionState { pendingReview, approved, revisionRequested, missing }

/// A student's submission for a task.
class TaskSubmission {
  TaskSubmission({
    required this.id,
    required this.taskId,
    required this.student,
    this.taskTitle = '',
    this.kind = 'link',
    this.value = '',
    this.submittedAt,
    this.status = '',
    this.score,
    this.feedback,
    this.companyName,
  });

  final String id;
  final String taskId;
  final StudentRef student;
  final String taskTitle;
  final String kind;
  final String value;
  final DateTime? submittedAt;
  final String status;
  final num? score;
  final String? feedback;
  final String? companyName;

  SubmissionState get state {
    final s = status.toLowerCase();
    if (score != null ||
        s.contains('grad') ||
        s.contains('approv') ||
        s.contains('accept')) {
      return SubmissionState.approved;
    }
    if (s.contains('revis') || s.contains('return') || s.contains('reject')) {
      return SubmissionState.revisionRequested;
    }
    return SubmissionState.pendingReview;
  }
}

import '../entities/task_item.dart';
import '../entities/task_submission.dart';

abstract interface class TasksRepository {
  /// `GET /api/placements/:id/tasks`.
  Future<List<TaskItem>> getTasks(String placementId);

  /// `POST /api/placements/:id/tasks`.
  Future<TaskItem> createTask(
    String placementId, {
    required String title,
    required String description,
    required DateTime dueDate,
    num maxScore = 100,
    num weight = 20,
    bool allowLate = true,
  });

  /// `GET /api/tasks/:id/submissions`; [taskTitle] fills submissions that do
  /// not embed their task.
  Future<List<TaskSubmission>> getSubmissions(
    String taskId, {
    String? taskTitle,
  });

  /// `POST /api/submissions/:id/grade`.
  Future<void> gradeSubmission(
    String submissionId, {
    required num score,
    required String feedback,
    String? reason,
  });

  /// `POST /api/tasks/:id/submissions` (student).
  Future<void> submitTask(
    String taskId, {
    required String kind,
    required String value,
  });
}

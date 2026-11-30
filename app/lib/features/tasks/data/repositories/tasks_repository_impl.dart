import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_remote_data_source.dart';

class TasksRepositoryImpl implements TasksRepository {
  TasksRepositoryImpl(this._remote);

  final TasksRemoteDataSource _remote;

  @override
  Future<List<TaskItem>> getTasks(String placementId) =>
      _remote.tasks(placementId);

  @override
  Future<TaskItem> createTask(
    String placementId, {
    required String title,
    required String description,
    required DateTime dueDate,
    num maxScore = 100,
    num weight = 20,
    bool allowLate = true,
  }) => _remote.createTask(
    placementId,
    title: title,
    description: description,
    dueDate: dueDate,
    maxScore: maxScore,
    weight: weight,
    allowLate: allowLate,
  );

  @override
  Future<List<TaskSubmission>> getSubmissions(
    String taskId, {
    String? taskTitle,
  }) => _remote.submissions(taskId, taskTitle: taskTitle);

  @override
  Future<void> gradeSubmission(
    String submissionId, {
    required num score,
    required String feedback,
    String? reason,
  }) => _remote.gradeSubmission(
    submissionId,
    score: score,
    feedback: feedback,
    reason: reason,
  );

  @override
  Future<void> submitTask(
    String taskId, {
    required String kind,
    required String value,
  }) => _remote.submitTask(taskId, kind: kind, value: value);
}

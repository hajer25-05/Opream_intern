import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';
import '../models/task_models.dart';

class TasksRemoteDataSource extends CachedRemoteSource {
  TasksRemoteDataSource(super.api, super.cache);

  Future<List<TaskItem>> tasks(
    String placementId, {
    int limit = CachedRemoteSource.defaultLimit,
  }) async => (await listGet(
    '/api/placements/$placementId/tasks',
    keys: ['tasks'],
    limit: limit,
  )).map(taskItemFromJson).toList();

  Future<TaskItem> createTask(
    String placementId, {
    required String title,
    required String description,
    required DateTime dueDate,
    num maxScore = 100,
    num weight = 20,
    bool allowLate = true,
  }) async {
    final res = await api.post(
      '/api/placements/$placementId/tasks',
      body: {
        'title': title,
        'description': description,
        'dueDate': dueDate.toUtc().toIso8601String(),
        'maxScore': maxScore,
        'weight': weight,
        'allowLateSubmission': allowLate,
      },
    );
    return taskItemFromJson(J.obj(res, ['task']));
  }

  Future<List<TaskSubmission>> submissions(
    String taskId, {
    String? taskTitle,
    int limit = CachedRemoteSource.defaultLimit,
  }) async =>
      (await listGet(
            '/api/tasks/$taskId/submissions',
            keys: ['submissions'],
            limit: limit,
          ))
          .map(
            (j) =>
                taskSubmissionFromJson(j, taskId: taskId, taskTitle: taskTitle),
          )
          .toList();

  Future<void> gradeSubmission(
    String submissionId, {
    required num score,
    required String feedback,
    String? reason,
  }) => api.post(
    '/api/submissions/$submissionId/grade',
    body: {'score': score, 'feedback': feedback, 'reason': ?reason},
  );

  Future<void> submitTask(
    String taskId, {
    required String kind,
    required String value,
  }) => api.post(
    '/api/tasks/$taskId/submissions',
    body: {'kind': kind, 'value': value},
  );
}

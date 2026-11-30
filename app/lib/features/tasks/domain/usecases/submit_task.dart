import '../repositories/tasks_repository.dart';

/// A student submits a task (`kind`: link / text / file name).
class SubmitTask {
  const SubmitTask(this._repository);

  final TasksRepository _repository;

  Future<void> call(
    String taskId, {
    required String kind,
    required String value,
  }) => _repository.submitTask(taskId, kind: kind, value: value);
}

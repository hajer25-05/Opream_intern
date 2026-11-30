import '../entities/task_submission.dart';
import '../repositories/tasks_repository.dart';

class GetSubmissions {
  const GetSubmissions(this._repository);

  final TasksRepository _repository;

  Future<List<TaskSubmission>> call(String taskId, {String? taskTitle}) =>
      _repository.getSubmissions(taskId, taskTitle: taskTitle);
}

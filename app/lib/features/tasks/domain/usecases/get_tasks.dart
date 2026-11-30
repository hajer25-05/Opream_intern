import '../entities/task_item.dart';
import '../repositories/tasks_repository.dart';

class GetTasks {
  const GetTasks(this._repository);

  final TasksRepository _repository;

  Future<List<TaskItem>> call(String placementId) =>
      _repository.getTasks(placementId);
}

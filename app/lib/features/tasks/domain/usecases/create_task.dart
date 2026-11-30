import '../entities/task_item.dart';
import '../repositories/tasks_repository.dart';

class CreateTask {
  const CreateTask(this._repository);

  final TasksRepository _repository;

  Future<TaskItem> call(
    String placementId, {
    required String title,
    required String description,
    required DateTime dueDate,
    num maxScore = 100,
    num weight = 20,
    bool allowLate = true,
  }) => _repository.createTask(
    placementId,
    title: title,
    description: description,
    dueDate: dueDate,
    maxScore: maxScore,
    weight: weight,
    allowLate: allowLate,
  );
}

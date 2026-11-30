import '../repositories/tasks_repository.dart';

class GradeSubmission {
  const GradeSubmission(this._repository);

  final TasksRepository _repository;

  Future<void> call(
    String submissionId, {
    required num score,
    required String feedback,
    String? reason,
  }) => _repository.gradeSubmission(
    submissionId,
    score: score,
    feedback: feedback,
    reason: reason,
  );
}

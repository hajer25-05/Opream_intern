import '../repositories/exams_repository.dart';

class AutosaveAnswers {
  const AutosaveAnswers(this._repository);

  final ExamsRepository _repository;

  Future<void> call(String examId, Map<String, dynamic> answers) =>
      _repository.autosaveAnswers(examId, answers);
}

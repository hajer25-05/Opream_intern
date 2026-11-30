import '../repositories/exams_repository.dart';

class SubmitExam {
  const SubmitExam(this._repository);

  final ExamsRepository _repository;

  Future<void> call(String examId, Map<String, dynamic> answers) =>
      _repository.submitExam(examId, answers);
}

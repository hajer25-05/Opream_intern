import '../entities/exam_result.dart';
import '../repositories/exams_repository.dart';

class GetExamResult {
  const GetExamResult(this._repository);

  final ExamsRepository _repository;

  Future<ExamResult> call(String examId) => _repository.getExamResult(examId);
}

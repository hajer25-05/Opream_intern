import '../entities/exam.dart';
import '../repositories/exams_repository.dart';

class GetExam {
  const GetExam(this._repository);

  final ExamsRepository _repository;

  Future<Exam> call(String id) => _repository.getExam(id);
}

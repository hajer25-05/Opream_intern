import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';
import '../../domain/repositories/exams_repository.dart';
import '../datasources/exams_remote_data_source.dart';

class ExamsRepositoryImpl implements ExamsRepository {
  ExamsRepositoryImpl(this._remote);

  final ExamsRemoteDataSource _remote;

  @override
  Future<Exam> getExam(String id) => _remote.exam(id);

  @override
  Future<void> autosaveAnswers(String examId, Map<String, dynamic> answers) =>
      _remote.autosaveAnswers(examId, answers);

  @override
  Future<void> submitExam(String examId, Map<String, dynamic> answers) =>
      _remote.submitExam(examId, answers);

  @override
  Future<ExamResult> getExamResult(String examId) => _remote.examResult(examId);
}

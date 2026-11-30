import '../entities/exam.dart';
import '../entities/exam_result.dart';

abstract interface class ExamsRepository {
  Future<Exam> getExam(String id);

  /// Saves in-progress answers (questionId -> answer).
  Future<void> autosaveAnswers(String examId, Map<String, dynamic> answers);

  Future<void> submitExam(String examId, Map<String, dynamic> answers);

  Future<ExamResult> getExamResult(String examId);
}

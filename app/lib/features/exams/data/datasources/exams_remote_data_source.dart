import '../../../../core/network/api_client.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';
import '../models/exam_models.dart';

/// Exam endpoints are never cached: answers and timers must be live.
class ExamsRemoteDataSource {
  ExamsRemoteDataSource(this.api);

  final ApiClient api;

  Future<Exam> exam(String id) async =>
      examFromJson(J.obj(await api.get('/api/exams/$id')));

  Future<void> autosaveAnswers(String examId, Map<String, dynamic> answers) =>
      api.put(
        '/api/exams/$examId/answers',
        body: {'answers': _answersPayload(answers)},
      );

  Future<void> submitExam(String examId, Map<String, dynamic> answers) =>
      api.post(
        '/api/exams/$examId/submit',
        body: {'answers': _answersPayload(answers)},
      );

  Future<ExamResult> examResult(String examId) async =>
      examResultFromJson(J.obj(await api.get('/api/exams/$examId/result')));

  static List<Map<String, dynamic>> _answersPayload(
    Map<String, dynamic> answers,
  ) => answers.entries
      .map((e) => {'questionId': e.key, 'answer': e.value})
      .toList();
}

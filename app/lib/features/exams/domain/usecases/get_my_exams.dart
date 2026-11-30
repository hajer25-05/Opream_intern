import '../../../applications/domain/entities/application.dart';
import '../entities/student_exam_entry.dart';
import '../repositories/exams_repository.dart';

/// The API has no "my exams" list; exams are discovered through the
/// student's applications (application.examId / opportunity.examId). An exam
/// that fails to load is returned with its [StudentExamEntry.error].
class GetMyExams {
  const GetMyExams(this._repository);

  final ExamsRepository _repository;

  Future<List<StudentExamEntry>> call(List<Application> applications) {
    final withExam = applications
        .where((a) => a.examId != null && a.examId!.isNotEmpty)
        .toList();
    return Future.wait(
      withExam.map((a) async {
        try {
          return StudentExamEntry(
            examId: a.examId!,
            application: a,
            exam: await _repository.getExam(a.examId!),
          );
        } catch (e) {
          return StudentExamEntry(examId: a.examId!, application: a, error: e);
        }
      }),
    );
  }
}

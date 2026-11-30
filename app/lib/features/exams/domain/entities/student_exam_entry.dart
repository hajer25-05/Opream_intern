import '../../../applications/domain/entities/application.dart';
import 'exam.dart';

/// An exam reachable by the student, with the application it belongs to.
class StudentExamEntry {
  StudentExamEntry({
    required this.examId,
    required this.application,
    this.exam,
    this.error,
  });

  final String examId;
  final Application application;
  final Exam? exam;
  final Object? error;
}

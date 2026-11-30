import '../../../applications/domain/entities/application.dart';
import '../../domain/entities/exam.dart';
import '../../domain/entities/exam_result.dart';

/// Client-side availability of an exam for the signed-in student.
/// The API has no explicit state field for this, so it is derived from the
/// exam window (startsAt / endsAt), the exam status, submission info, the
/// application lifecycle and (on the intro screen) `GET /api/exams/{id}/result`.
enum ExamAvailability { available, upcoming, closed, submitted, unavailable }

ExamAvailability examAvailability(
  Exam? exam, {
  Application? application,
  ExamResult? result,
  DateTime? now,
}) {
  if (exam == null) return ExamAvailability.unavailable;
  if (examIsSubmitted(exam, application, result: result)) {
    return ExamAvailability.submitted;
  }
  final t = now ?? DateTime.now();
  if (exam.startsAt != null && exam.startsAt!.isAfter(t)) {
    return ExamAvailability.upcoming;
  }
  if (exam.endsAt != null && exam.endsAt!.isBefore(t)) {
    return ExamAvailability.closed;
  }
  final s = exam.status.toLowerCase();
  if (s.contains('draft') || s.contains('schedul')) {
    return ExamAvailability.upcoming;
  }
  if (s.contains('close') || s.contains('archiv') || s.contains('expired')) {
    return ExamAvailability.closed;
  }
  // Nothing to answer (not published yet / no time allotted): never startable.
  if (exam.questions.isEmpty || exam.durationMinutes <= 0) {
    return ExamAvailability.unavailable;
  }
  return ExamAvailability.available;
}

/// Application stages that come after the assessment
/// (Exam Scheduled → Exam Passed | Exam Failed → Interview Scheduled →
/// Accepted | Waitlisted | Rejected). "Rejected" is left out on purpose: it can
/// also happen at screening, before any exam.
const _postExamStages = [
  'exampassed',
  'examfailed',
  'interview',
  'accepted',
  'waitlist',
  'offer',
  'placed',
  'hired',
];

bool applicationIsPastExam(Application? application) {
  if (application == null) return false;
  final s = application.status.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  return _postExamStages.any(s.contains);
}

/// True when a `GET /api/exams/{id}/result` payload carries an actual result.
bool examResultIsSubmission(ExamResult? r) {
  if (r == null) return false;
  final s = r.status.toLowerCase();
  if (s.contains('not') || s.contains('progress')) return false;
  return r.score != null ||
      r.percentage != null ||
      r.passed != null ||
      r.pendingManual ||
      s.isNotEmpty;
}

bool examIsSubmitted(
  Exam exam,
  Application? application, {
  ExamResult? result,
}) =>
    exam.submitted ||
    examResultIsSubmission(result) ||
    (application != null &&
        (application.examCompletedAt != null ||
            application.examScore != null ||
            applicationIsPastExam(application)));

String examAvailabilityLabel(ExamAvailability a) => switch (a) {
  ExamAvailability.available => 'Available',
  ExamAvailability.upcoming => 'Upcoming',
  ExamAvailability.closed => 'Closed',
  ExamAvailability.submitted => 'Submitted',
  ExamAvailability.unavailable => 'Unavailable',
};

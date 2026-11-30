import '../../../placements/domain/entities/student_ref.dart';

/// A student on a session's attendance list, as the mentor sessions screen
/// shows it.
class SessionAttendee {
  SessionAttendee({
    required this.student,
    required this.present,
    required this.status,
  });

  final StudentRef student;

  /// Checked in (present / late / attended).
  final bool present;

  /// Display status ("Present", "Late", "Pending", ...).
  final String status;
}

import '../../../placements/domain/entities/student_ref.dart';

enum AttendanceMark { present, late, absent, excused, excusePending, none }

/// One row of a session's attendance roster (mentor "Take attendance").
class AttendanceRosterEntry {
  AttendanceRosterEntry({
    required this.student,
    required this.mark,
    this.attendanceId,
    this.checkInAt,
    this.excusePending = false,
    this.excuseReason,
    this.gender = '',
    String? key,
  }) : key = student.id.isNotEmpty ? student.id : (key ?? '');

  final StudentRef student;
  final AttendanceMark mark;
  final String? attendanceId;
  final DateTime? checkInAt;
  final bool excusePending;
  final String? excuseReason;
  final String gender;

  /// Stable row key: the student id, or a synthetic per-row key when the
  /// backend sent no student id.
  final String key;

  /// Only rows with a real student id can be sent to manual marking.
  bool get canMark => student.id.isNotEmpty;

  factory AttendanceRosterEntry.fromStudent(
    StudentRef s, {
    String gender = '',
    String? key,
  }) => AttendanceRosterEntry(
    student: s,
    mark: AttendanceMark.none,
    gender: gender,
    key: key,
  );
}

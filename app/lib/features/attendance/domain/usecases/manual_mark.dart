import '../repositories/attendance_repository.dart';

/// Marks a student's attendance by hand (`status`: Present / Late / Absent /
/// Excused) with an audited reason.
class ManualMark {
  const ManualMark(this._repository);

  final AttendanceRepository _repository;

  Future<void> call({
    required String sessionId,
    required String studentId,
    required String status,
    required String reason,
  }) => _repository.manualMark(
    sessionId: sessionId,
    studentId: studentId,
    status: status,
    reason: reason,
  );
}

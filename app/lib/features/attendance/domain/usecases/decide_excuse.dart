import '../repositories/attendance_repository.dart';

/// Accepts or rejects a student's excuse.
class DecideExcuse {
  const DecideExcuse(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(String attendanceId, {required bool accept}) =>
      _repository.decideExcuse(attendanceId, accept: accept);
}

import '../repositories/attendance_repository.dart';

class SubmitExcuse {
  const SubmitExcuse(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(String sessionId, String reason) =>
      _repository.submitExcuse(sessionId, reason);
}

import '../entities/check_in.dart';
import '../repositories/attendance_repository.dart';

class CheckIn {
  const CheckIn(this._repository);

  final AttendanceRepository _repository;

  Future<CheckInResult> call(CheckInRequest request) =>
      _repository.checkIn(request);
}

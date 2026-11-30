import '../repositories/attendance_repository.dart';

class CheckOut {
  const CheckOut(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(String sessionId, {double? latitude, double? longitude}) =>
      _repository.checkOut(sessionId, latitude: latitude, longitude: longitude);
}

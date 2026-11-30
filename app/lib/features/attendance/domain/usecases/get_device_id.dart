import '../repositories/attendance_repository.dart';

class GetDeviceId {
  const GetDeviceId(this._repository);

  final AttendanceRepository _repository;

  String call() => _repository.getDeviceId();
}

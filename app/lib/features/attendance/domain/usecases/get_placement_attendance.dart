import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

class GetPlacementAttendance {
  const GetPlacementAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<List<AttendanceRecord>> call(String placementId) =>
      _repository.getPlacementAttendance(placementId);
}

import '../entities/attendance_overview.dart';
import '../repositories/attendance_repository.dart';

/// The signed-in student's attendance in one placement.
class GetAttendanceOverview {
  const GetAttendanceOverview(this._repository);

  final AttendanceRepository _repository;

  Future<AttendanceOverview> call(String placementId) =>
      _repository.getAttendanceOverview(placementId);
}

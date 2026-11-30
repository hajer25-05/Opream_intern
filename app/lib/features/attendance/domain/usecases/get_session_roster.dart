import '../entities/attendance_roster_entry.dart';
import '../repositories/attendance_repository.dart';

class GetSessionRoster {
  const GetSessionRoster(this._repository);

  final AttendanceRepository _repository;

  Future<List<AttendanceRosterEntry>> call(String sessionId) =>
      _repository.getSessionRoster(sessionId);
}

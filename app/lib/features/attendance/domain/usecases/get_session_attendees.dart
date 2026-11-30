import '../entities/session_attendee.dart';
import '../repositories/attendance_repository.dart';

class GetSessionAttendees {
  const GetSessionAttendees(this._repository);

  final AttendanceRepository _repository;

  Future<List<SessionAttendee>> call(String sessionId) =>
      _repository.getSessionAttendees(sessionId);
}

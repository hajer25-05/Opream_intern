import '../../domain/entities/attendance_overview.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import '../../domain/entities/check_in.dart';
import '../../domain/entities/session_attendee.dart';
import '../../domain/entities/session_qr_code.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_local_data_source.dart';
import '../datasources/attendance_remote_data_source.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._remote, this._local);

  final AttendanceRemoteDataSource _remote;
  final AttendanceLocalDataSource _local;

  @override
  Future<List<AttendanceRecord>> getPlacementAttendance(String placementId) =>
      _remote.placementAttendance(placementId);

  @override
  Future<SessionQrCode> getSessionQr(String sessionId) =>
      _remote.sessionQr(sessionId);

  @override
  Future<List<AttendanceRosterEntry>> getSessionRoster(String sessionId) =>
      _remote.sessionRoster(sessionId);

  @override
  Future<List<SessionAttendee>> getSessionAttendees(String sessionId) =>
      _remote.sessionAttendees(sessionId);

  @override
  Future<void> manualMark({
    required String sessionId,
    required String studentId,
    required String status,
    required String reason,
  }) => _remote.manualMark(
    sessionId: sessionId,
    studentId: studentId,
    status: status,
    reason: reason,
  );

  @override
  Future<void> decideExcuse(String attendanceId, {required bool accept}) =>
      _remote.decideExcuse(attendanceId, accept ? 'accept' : 'reject');

  @override
  Future<AttendanceOverview> getAttendanceOverview(String placementId) =>
      _remote.attendanceOverview(placementId);

  @override
  Future<CheckInResult> checkIn(CheckInRequest request) =>
      _remote.checkIn(request);

  @override
  Future<void> checkOut(
    String sessionId, {
    double? latitude,
    double? longitude,
  }) => _remote.checkOut(sessionId, latitude: latitude, longitude: longitude);

  @override
  Future<void> submitExcuse(String sessionId, String reason) =>
      _remote.submitExcuse(sessionId, reason);

  @override
  String getDeviceId() => _local.deviceId();

  @override
  Set<String> getSubmittedExcuses() => _local.submittedExcuses();

  @override
  Future<void> saveSubmittedExcuses(Set<String> sessionIds) =>
      _local.writeSubmittedExcuses(sessionIds);
}

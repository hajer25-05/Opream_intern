import '../../../../core/network/cached_remote_source.dart';
import '../../../../core/network/json.dart';
import '../../domain/entities/attendance_overview.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import '../../domain/entities/check_in.dart';
import '../../domain/entities/session_attendee.dart';
import '../../domain/entities/session_qr_code.dart';
import '../models/attendance_models.dart';

class AttendanceRemoteDataSource extends CachedRemoteSource {
  AttendanceRemoteDataSource(super.api, super.cache);

  Future<List<AttendanceRecord>> placementAttendance(
    String placementId,
  ) async => J
      .list(await cachedGet('/api/placements/$placementId/attendance'), [
        'attendance',
        'records',
      ])
      .map(attendanceRecordFromJson)
      .toList();

  /// `GET /api/placements/:id/attendance` (records + optional summary).
  Future<AttendanceOverview> attendanceOverview(String placementId) async =>
      attendanceOverviewFromJson(
        await cachedGet('/api/placements/$placementId/attendance'),
      );

  Future<SessionQrCode> sessionQr(String sessionId) async =>
      sessionQrCodeFromJson(
        J.obj(await api.get('/api/sessions/$sessionId/qr')),
      );

  Future<List<Json>> _roster(String sessionId) async => J.list(
    await api.get('/api/sessions/$sessionId/attendance'),
    ['attendance', 'roster'],
  );

  Future<List<AttendanceRosterEntry>> sessionRoster(String sessionId) async =>
      attendanceRosterFromJson(await _roster(sessionId));

  Future<List<SessionAttendee>> sessionAttendees(String sessionId) async =>
      sessionAttendeesFromJson(await _roster(sessionId));

  Future<void> manualMark({
    required String sessionId,
    required String studentId,
    required String status,
    required String reason,
  }) => api.post(
    '/api/attendance/manual',
    body: {
      'sessionId': sessionId,
      'studentId': studentId,
      'status': status,
      'reason': reason,
    },
  );

  /// `decision`: `accept` | `reject`.
  Future<void> decideExcuse(String attendanceId, String decision) => api.post(
    '/api/attendance/$attendanceId/excuse/decision',
    body: {'decision': decision},
  );

  Future<CheckInResult> checkIn(CheckInRequest request) async =>
      checkInResultFromJson(
        await api.post(
          '/api/attendance/check-in',
          body: checkInRequestToJson(request),
        ),
      );

  Future<void> checkOut(
    String sessionId, {
    double? latitude,
    double? longitude,
  }) => api.post(
    '/api/attendance/check-out',
    body: {
      'sessionId': sessionId,
      'latitude': ?latitude,
      'longitude': ?longitude,
    },
  );

  Future<void> submitExcuse(String sessionId, String reason) => api.post(
    '/api/attendance/excuses',
    body: {'sessionId': sessionId, 'reason': reason},
  );
}

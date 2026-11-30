import '../entities/attendance_overview.dart';
import '../entities/attendance_record.dart';
import '../entities/attendance_roster_entry.dart';
import '../entities/check_in.dart';
import '../entities/session_attendee.dart';
import '../entities/session_qr_code.dart';

abstract interface class AttendanceRepository {
  // ---- Mentor ---------------------------------------------------------------

  /// `GET /api/placements/:id/attendance` as records (mentor view).
  Future<List<AttendanceRecord>> getPlacementAttendance(String placementId);

  /// `GET /api/sessions/:id/qr`.
  Future<SessionQrCode> getSessionQr(String sessionId);

  /// `GET /api/sessions/:id/attendance` as take-attendance roster rows.
  Future<List<AttendanceRosterEntry>> getSessionRoster(String sessionId);

  /// `GET /api/sessions/:id/attendance` as the sessions screen's attendee list.
  Future<List<SessionAttendee>> getSessionAttendees(String sessionId);

  /// `POST /api/attendance/manual` (audited [reason]).
  Future<void> manualMark({
    required String sessionId,
    required String studentId,
    required String status,
    required String reason,
  });

  /// `POST /api/attendance/:id/excuse/decision`.
  Future<void> decideExcuse(String attendanceId, {required bool accept});

  // ---- Student --------------------------------------------------------------

  /// `GET /api/placements/:id/attendance` as the student's overview.
  Future<AttendanceOverview> getAttendanceOverview(String placementId);

  /// `POST /api/attendance/check-in`.
  Future<CheckInResult> checkIn(CheckInRequest request);

  /// `POST /api/attendance/check-out`.
  Future<void> checkOut(
    String sessionId, {
    double? latitude,
    double? longitude,
  });

  /// `POST /api/attendance/excuses`.
  Future<void> submitExcuse(String sessionId, String reason);

  /// A random id generated once per install (sent with check-ins).
  String getDeviceId();

  /// Sessions the student submitted an excuse for on this device (no GET for
  /// "my excuses" exists).
  Set<String> getSubmittedExcuses();

  Future<void> saveSubmittedExcuses(Set<String> sessionIds);
}

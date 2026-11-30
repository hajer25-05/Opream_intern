import '../../../attendance/domain/entities/attendance_record.dart';
import '../../../placements/domain/entities/student_ref.dart';
import 'session_geofence.dart';

export 'session_geofence.dart';

class TrainingSession {
  TrainingSession({
    required this.id,
    required this.title,
    this.startTime,
    this.endTime,
    this.status = '',
    this.location,
    this.meetingUrl,
    this.placementId,
    this.trackLabel,
    this.attendees = const [],
    this.attendeeCount,
    this.description,
    this.type,
    this.branchId,
    this.latitude,
    this.longitude,
    this.radius,
    this.branchName,
    this.geofence = const SessionGeofence(),
    this.declaredOnline = false,
    this.myAttendance,
  });

  /// Branch / geofence (`POST /api/sessions` takes branchId, latitude,
  /// longitude, radius; locations come back as `{lng, lat}`).
  final String? branchId;
  final double? latitude;
  final double? longitude;

  /// Geofence radius in metres.
  final double? radius;

  final String id;
  final String title;
  final DateTime? startTime;
  final DateTime? endTime;
  final String status;
  final String? location;
  final String? meetingUrl;
  final String? placementId;
  final String? trackLabel;
  final List<StudentRef> attendees;
  final int? attendeeCount;
  final String? description;

  /// e.g. "1-on-1", "Office Hours", "Group".
  final String? type;

  /// Name of the session's branch, when populated.
  final String? branchName;

  /// The branch / geofence values exactly as `POST /api/sessions` takes
  /// them, reused when the mentor creates another session.
  final SessionGeofence geofence;

  /// The session declares itself online / virtual (mode or flag fields).
  final bool declaredOnline;

  /// The signed-in student's own attendance, when the session embeds it.
  final AttendanceRecord? myAttendance;

  bool get isCancelled => status.toLowerCase().contains('cancel');

  bool get isCompleted {
    final s = status.toLowerCase();
    if (s.contains('complete') || s.contains('done') || s.contains('closed'))
      return true;
    return endTime != null && endTime!.isBefore(DateTime.now());
  }

  bool get isOfficeHours => (type ?? title).toLowerCase().contains('office');
}

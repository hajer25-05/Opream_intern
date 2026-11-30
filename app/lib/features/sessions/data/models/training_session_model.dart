import '../../../../core/network/json.dart';
import '../../../attendance/data/models/attendance_models.dart';
import '../../../attendance/domain/entities/attendance_record.dart';
import '../../../placements/data/models/placement_models.dart';
import '../../domain/entities/training_session.dart';

TrainingSession trainingSessionFromJson(Json j) {
  final branch = J.child(j, ['branch', 'branchId']);
  final atts = J.children(j, [
    'attendees',
    'students',
    'participants',
    'attendance',
  ]);
  final location = J.name(j, [
    'locationName',
    'location',
    'room',
    'branchName',
  ]);
  final id = J.id(j, ['sessionId']);
  return TrainingSession(
    id: id,
    title: J.str(j, ['title', 'name'], 'Session'),
    startTime: J.date(j, ['startTime', 'startsAt', 'start', 'date']),
    endTime: J.date(j, ['endTime', 'endsAt', 'end']),
    status: J.str(j, ['status']),
    // `location` may be a `{lng, lat}` object (no name) — then the branch name is used.
    location:
        (location.isEmpty ? null : location) ??
        J.strOrNull(branch, ['name', 'city']),
    meetingUrl: J.strOrNull(j, [
      'meetingUrl',
      'meetingLink',
      'joinUrl',
      'link',
    ]),
    placementId: J.ref(j, ['placementId', 'placement']),
    branchId: J.ref(j, ['branchId', 'branch']),
    latitude:
        J.numberOrNull(j, ['location.lat', 'latitude', 'lat']) ??
        J.numberOrNull(branch, ['location.lat', 'latitude', 'lat']),
    longitude:
        J.numberOrNull(j, ['location.lng', 'longitude', 'lng']) ??
        J.numberOrNull(branch, ['location.lng', 'longitude', 'lng']),
    radius:
        J.numberOrNull(j, ['radius', 'geofenceRadius']) ??
        J.numberOrNull(branch, ['geofenceRadius', 'radius']),
    trackLabel: J.strOrNull(j, ['track', 'trackTitle', 'cohort']),
    attendees: atts
        .map(
          (a) => J.child(a, ['student', 'studentId']) != null
              ? studentRefFromAny(a)
              : studentRefFromJson(a),
        )
        .toList(),
    attendeeCount: J.pick(j, ['attendeeCount', 'studentsCount']) == null
        ? null
        : J.integer(j, ['attendeeCount', 'studentsCount']),
    description: J.strOrNull(j, ['description', 'agenda', 'notes', 'focus']),
    type: J.strOrNull(j, ['type', 'kind', 'sessionType']),
    branchName: J.strOrNull(j, ['branch.name', 'branchName', 'branch.city']),
    geofence: SessionGeofence(
      branchId: J.strOrNull(j, ['branchId', 'branch.id', 'branch._id']),
      latitude: J.numberOrNull(j, ['latitude', 'lat']),
      longitude: J.numberOrNull(j, ['longitude', 'lng']),
      radius: J.numberOrNull(j, ['radius']),
    ),
    declaredOnline: _declaredOnline(j),
    myAttendance: _myAttendance(j, id),
  );
}

/// Mode / flag fields that mark a session as online (no GPS needed).
bool _declaredOnline(Json j) {
  if (J.boolean(j, ['isOnline', 'is_online', 'online', 'virtual', 'isVirtual']))
    return true;
  final mode = J.str(j, [
    'mode',
    'deliveryMode',
    'delivery_mode',
    'locationType',
    'format',
    'type',
  ]).toLowerCase();
  return mode.contains('online') ||
      mode.contains('virtual') ||
      mode.contains('remote');
}

/// The student's own attendance embedded in the session JSON
/// (`myAttendance`, `attendanceRecord`, ... or flat check-in fields).
AttendanceRecord? _myAttendance(Json j, String sessionId) {
  final embedded = J.child(j, [
    'myAttendance',
    'my_attendance',
    'attendanceRecord',
    'myRecord',
    'record',
  ]);
  if (embedded != null) {
    final r = attendanceRecordFromJson(embedded);
    // `attendanceRecordFromJson` defaults a missing status to "Absent"; an
    // embedded record without a status means "nothing recorded yet".
    if (J.strOrNull(embedded, ['status', 'attendanceStatus']) != null) return r;
    return AttendanceRecord(
      id: r.id,
      status: 'Pending',
      sessionId: r.sessionId ?? sessionId,
      sessionTitle: r.sessionTitle,
      date: r.date,
      checkInAt: r.checkInAt,
      checkOutAt: r.checkOutAt,
    );
  }
  final checkIn = J.date(j, ['checkInAt', 'checkedInAt', 'checkInTime']);
  if (checkIn != null) {
    return AttendanceRecord(
      id: '',
      status: J.str(j, ['attendanceStatus', 'myStatus'], 'Present'),
      sessionId: sessionId,
      checkInAt: checkIn,
      checkOutAt: J.date(j, ['checkOutAt', 'checkedOutAt', 'checkOutTime']),
    );
  }
  return null;
}

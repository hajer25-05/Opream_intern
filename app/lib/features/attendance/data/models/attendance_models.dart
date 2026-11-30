import '../../../../core/network/json.dart';
import '../../../placements/data/models/placement_models.dart';
import '../../../placements/domain/entities/student_ref.dart';
import '../../domain/entities/attendance_overview.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import '../../domain/entities/attendance_status.dart';
import '../../domain/entities/check_in.dart';
import '../../domain/entities/session_attendee.dart';
import '../../domain/entities/session_qr_code.dart';

AttendanceRecord attendanceRecordFromJson(Json j) => AttendanceRecord(
  id: J.id(j, ['attendanceId']),
  status: J.str(j, ['status'], 'Absent'),
  sessionId: J.ref(j, ['sessionId', 'session']),
  sessionTitle: J.strOrNull(j, ['session.title', 'sessionTitle']),
  date: J.date(j, ['session.startTime', 'date', 'createdAt']),
  checkInAt: J.date(j, ['checkInAt', 'checkInTime', 'checkedInAt']),
  checkOutAt: J.date(j, ['checkOutAt', 'checkOutTime', 'checkedOutAt']),
);

/// Parsed `GET /api/placements/:id/attendance` (student view).
///
/// Accepts a bare list of records or `{attendance|records: [...], summary|stats: {...}}`.
/// Counts and rate come from the summary when present, else are computed from
/// the records (rate = (present + late) / (present + late + absent); excused
/// sessions are left out of the denominator).
AttendanceOverview attendanceOverviewFromJson(
  dynamic res, {
  double? fallbackRate,
}) {
  final records = J
      .list(res, ['attendance', 'records', 'history'])
      .map(attendanceRecordFromJson)
      .toList();
  final body = J.obj(res);
  final summary =
      J.child(body, ['summary', 'stats', 'totals', 'counts']) ?? body;
  int count(List<String> keys, AttStatus st) {
    final v = J.pick(summary, keys);
    if (v is num) return v.round();
    if (v is String && int.tryParse(v) != null) return int.parse(v);
    return records.where((r) => attStatusOf(r.status) == st).length;
  }

  final present = count([
    'present',
    'presentCount',
    'present_count',
  ], AttStatus.present);
  final late = count(['late', 'lateCount', 'late_count'], AttStatus.late);
  final absent = count([
    'absent',
    'absentCount',
    'absent_count',
  ], AttStatus.absent);
  final excused = count([
    'excused',
    'excusedCount',
    'excused_count',
  ], AttStatus.excused);
  var rate = J.numberOrNull(summary, [
    'attendanceRate',
    'attendance_rate',
    'rate',
    'percentage',
    'attendancePercentage',
  ]);
  if (rate != null && rate > 0 && rate <= 1) rate *= 100;
  final counted = present + late + absent;
  rate ??= counted > 0 ? (present + late) * 100 / counted : fallbackRate;
  return AttendanceOverview(
    records: records,
    present: present,
    late: late,
    absent: absent,
    excused: excused,
    rate: rate?.clamp(0, 100).toDouble(),
  );
}

// ---------------------------------------------------------------------------
// Session roster (`GET /api/sessions/:id/attendance`)
// ---------------------------------------------------------------------------

/// Parses raw roster rows. Rows are de-duplicated by student id only (never by
/// display name). Rows without a student id are kept under a synthetic key so
/// they still show, but they can't be marked (see
/// [AttendanceRosterEntry.canMark]); rows with no information at all are
/// dropped.
List<AttendanceRosterEntry> attendanceRosterFromJson(List<Json> raw) {
  final seen = <String>{};
  final entries = <AttendanceRosterEntry>[];
  for (final (i, r) in raw.indexed) {
    final e = attendanceRosterEntryFromJson(r, key: '_row$i');
    if (e.student.id.isEmpty) {
      if (e.student.name == 'Student' &&
          e.mark == AttendanceMark.none &&
          e.attendanceId == null)
        continue;
    } else if (!seen.add(e.student.id)) {
      continue;
    }
    entries.add(e);
  }
  return entries;
}

AttendanceMark _parseMark(String raw) {
  final s = raw.toLowerCase();
  if (s.isEmpty) return AttendanceMark.none;
  if (s.contains('excus') && s.contains('pend'))
    return AttendanceMark.excusePending;
  if (s.contains('excus')) return AttendanceMark.excused;
  if (s.contains('late')) return AttendanceMark.late;
  if (s.contains('absent') || s.contains('miss')) return AttendanceMark.absent;
  if (s.contains('present') || s.contains('attend') || s.contains('check'))
    return AttendanceMark.present;
  return AttendanceMark.none;
}

/// One roster row. Accepts three shapes:
///  * attendance records with a nested `student` ({id, name|firstName/lastName,
///    department, gender, ...}) — `id` is the attendance id;
///  * flat attendance records `{id, sessionId, studentId: 'stu-1', status,
///    studentName?}` — `id` is the attendance id, `studentId` the student;
///  * bare student objects with an optional nested `attendance` record —
///    `id` is the student id.
AttendanceRosterEntry attendanceRosterEntryFromJson(Json r, {String? key}) {
  const studentKeys = ['student', 'studentId', 'intern'];
  final nestedStudent = J.child(r, studentKeys);
  final rawSid = J.pick(r, ['studentId', 'student_id', 'internId']);
  final scalarSid = rawSid is String || rawSid is num
      ? rawSid.toString().trim()
      : null;
  // A flat attendance record: student referenced by a scalar id, or a row
  // bound to a session without any nested student object.
  final flatRecord =
      nestedStudent == null &&
      (scalarSid != null ||
          J.pick(r, ['sessionId', 'session_id', 'session']) != null);

  final StudentRef student;
  if (nestedStudent != null) {
    student = studentRefFromAny(r, studentKeys);
  } else if (flatRecord) {
    var name = J.str(r, [
      'studentName',
      'student_name',
      'studentFullName',
      'student.name',
      'fullName',
      'name',
    ]);
    if (name.isEmpty) {
      name =
          '${J.str(r, ['studentFirstName', 'firstName'])} ${J.str(r, ['studentLastName', 'lastName'])}'
              .trim();
    }
    student = StudentRef(
      id: scalarSid ?? '',
      name: name.isEmpty ? 'Student' : name,
      department: J.strOrNull(r, ['studentDepartment', 'department', 'major']),
      avatarUrl: J.strOrNull(r, ['studentAvatarUrl', 'avatarUrl', 'avatar']),
    );
  } else {
    student = studentRefFromJson(r);
  }
  final nestedRecord = nestedStudent == null && !flatRecord
      ? J.child(r, ['attendance', 'record', 'attendanceRecord'])
      : null;
  final rec = nestedRecord ?? r;

  final excuse = J.child(rec, ['excuse', 'excuseRequest']);
  var mark = _parseMark(J.str(rec, ['status', 'attendanceStatus', 'state']));
  final checkIn = J.date(rec, [
    'checkInAt',
    'checkInTime',
    'checkedInAt',
    'checkIn',
    'check_in_at',
  ]);
  if (mark == AttendanceMark.none && checkIn != null)
    mark = AttendanceMark.present;

  final excuseStatus = J.str(excuse, [
    'status',
    'decision',
    'state',
  ], J.str(rec, ['excuseStatus', 'excuse_status']));
  final hasExcuse =
      excuse != null ||
      J.pick(rec, ['excuseStatus', 'excuse_status', 'excuseReason']) != null;
  final pending =
      mark == AttendanceMark.excusePending ||
      (hasExcuse &&
          (excuseStatus.isEmpty ||
              excuseStatus.toLowerCase().contains('pend')));

  String? attendanceId;
  if (nestedStudent != null || flatRecord) {
    attendanceId = J.strOrNull(r, [
      'attendanceId',
      'attendance_id',
      'id',
      '_id',
    ]);
  } else {
    attendanceId =
        J.strOrNull(r, ['attendanceId', 'attendance_id']) ??
        (nestedRecord == null
            ? null
            : J.strOrNull(nestedRecord, ['id', '_id']));
  }

  return AttendanceRosterEntry(
    student: student,
    mark: mark,
    attendanceId: attendanceId,
    checkInAt: checkIn,
    excusePending: pending,
    excuseReason:
        J.strOrNull(excuse, ['reason', 'text', 'note']) ??
        (pending ? J.strOrNull(rec, ['excuseReason', 'reason']) : null),
    gender: J.str(nestedStudent ?? r, [
      'gender',
      'sex',
      'user.gender',
      'studentGender',
    ]),
    key: key,
  );
}

/// Roster rows as the mentor sessions screen lists them.
List<SessionAttendee> sessionAttendeesFromJson(List<Json> raw) =>
    raw.map(sessionAttendeeFromJson).toList();

SessionAttendee sessionAttendeeFromJson(Json r) {
  final student = J.child(r, ['student', 'studentId']) != null
      ? studentRefFromAny(r)
      : studentRefFromJson(r);
  final present = _rosterPresent(r);
  final st = J.str(r, ['status', 'attendanceStatus', 'state']);
  final status = st.isNotEmpty
      ? st[0].toUpperCase() + st.substring(1).toLowerCase()
      : (present ? 'Present' : 'Pending');
  return SessionAttendee(student: student, present: present, status: status);
}

bool _rosterPresent(Json r) {
  final st = J.str(r, ['status', 'attendanceStatus', 'state']).toLowerCase();
  if (st.contains('absent') || st.contains('excused')) return false;
  if (st.contains('present') ||
      st.contains('late') ||
      st.contains('check') ||
      st.contains('attend'))
    return true;
  return J.pick(r, ['checkInTime', 'checkedInAt', 'checkIn']) != null;
}

// ---------------------------------------------------------------------------
// QR / check-in
// ---------------------------------------------------------------------------

/// `GET /api/sessions/:id/qr`. The shape is undocumented; accepts
/// `{qrToken|token|qr_token, qrPayload?, expiresAt|expires_at, rotatesIn|ttl|ttlMs...}`
/// (optionally wrapped in `data`).
///
/// TTL: keys that say "ms" are milliseconds; other keys are seconds unless
/// the value is implausibly large for seconds (> 10 000, i.e. ~2.8 h).
SessionQrCode sessionQrCodeFromJson(Json j) {
  Duration? ttl;
  final ms = J.numberOrNull(j, [
    'ttlMs',
    'ttl_ms',
    'rotationMs',
    'rotation_ms',
    'rotatesInMs',
    'expiresInMs',
  ]);
  final n = J.numberOrNull(j, [
    'rotatesIn',
    'rotates_in',
    'ttl',
    'ttlSeconds',
    'ttl_seconds',
    'expiresIn',
    'expires_in',
    'rotationSeconds',
  ]);
  if (ms != null && ms > 0) {
    ttl = Duration(milliseconds: ms.round());
  } else if (n != null && n > 0) {
    ttl = Duration(milliseconds: (n > 10000 ? n : n * 1000).round());
  }
  return SessionQrCode(
    token: J.strOrNull(j, [
      'qrToken',
      'token',
      'qr_token',
      'qrCode',
      'qr',
      'code',
    ]),
    payload: J.strOrNull(j, ['qrPayload', 'qr_payload', 'payload', 'qrData']),
    ttl: ttl,
    expiresAt: J.date(j, [
      'expiresAt',
      'expires_at',
      'expiry',
      'validUntil',
      'valid_until',
    ]),
  );
}

Map<String, dynamic> checkInRequestToJson(CheckInRequest r) => {
  'sessionId': r.sessionId,
  'qrToken': r.qrToken,
  'isMockLocation': r.isMockLocation,
  'deviceId': r.deviceId,
  'latitude': ?r.latitude,
  'longitude': ?r.longitude,
  'accuracy': ?r.accuracy,
};

CheckInResult checkInResultFromJson(dynamic res) {
  final rec = J.obj(res, ['attendance', 'record', 'checkIn']);
  return CheckInResult(
    checkInAt: J.date(rec, [
      'checkInAt',
      'checkInTime',
      'checkedInAt',
      'createdAt',
    ]),
    isLate:
        attStatusOf(J.str(rec, ['status', 'attendanceStatus'])) ==
            AttStatus.late ||
        J.boolean(rec, ['isLate', 'late']),
  );
}

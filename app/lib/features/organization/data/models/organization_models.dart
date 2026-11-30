import '../../../../core/network/json.dart';
import '../../domain/entities/branch.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/mentor_profile.dart';
import '../../domain/entities/season.dart';

/// `{id, title, status, startDate, endDate, maxApplicationsPerStudent,
/// attendanceThreshold, passThreshold, closedAt}`.
Season seasonFromJson(Json j) {
  final maxApps = J.pick(j, ['maxApplicationsPerStudent', 'maxApplications']);
  return Season(
    id: J.id(j, ['seasonId']),
    title: J.str(j, ['title', 'name'], 'Season'),
    status: J.str(j, ['status']),
    startDate: J.date(j, ['startDate', 'startsAt']),
    endDate: J.date(j, ['endDate', 'endsAt']),
    maxApplicationsPerStudent: maxApps == null
        ? null
        : J.integer(j, ['maxApplicationsPerStudent', 'maxApplications']),
    attendanceThreshold: J.numberOrNull(j, ['attendanceThreshold']),
    passThreshold: J.numberOrNull(j, ['passThreshold']),
    closedAt: J.date(j, ['closedAt']),
  );
}

/// `{id, companyId, name, location:{lng, lat}, geofenceRadius, isActive}`.
/// Listed via `GET /api/branches?companyId=` as `{items}` (no paging) — admin
/// only; mentors get 403.
Branch branchFromJson(Json j) => Branch(
  id: J.id(j, ['branchId']),
  name: J.str(j, ['name', 'title'], 'Branch'),
  companyId: J.ref(j, ['companyId', 'company']),
  // GeoJSON-ish `{lng, lat}`; also accepts `coordinates: [lng, lat]`.
  latitude:
      J.numberOrNull(j, ['location.lat', 'latitude', 'lat']) ?? _coord(j, 1),
  longitude:
      J.numberOrNull(j, ['location.lng', 'location.lon', 'longitude', 'lng']) ??
      _coord(j, 0),
  geofenceRadius: J.numberOrNull(j, ['geofenceRadius', 'radius']),
  isActive: J.boolean(j, ['isActive', 'active'], true),
);

double? _coord(Json j, int i) {
  final c = J.pick(j, ['location.coordinates', 'coordinates']);
  if (c is List && c.length > i && c[i] is num) return (c[i] as num).toDouble();
  return null;
}

/// `GET /api/mentors` item (admin/company only): `{id, userId, name, account,
/// branchId, tracks:["Backend"], isActive, assignedStudents}`.
MentorProfile mentorProfileFromJson(Json j) {
  var name = J.name(j, ['name', 'fullName', 'user.name']);
  if (name.isEmpty) {
    name =
        '${J.str(j, ['firstName', 'user.firstName'])} ${J.str(j, ['lastName', 'user.lastName'])}'
            .trim();
  }
  return MentorProfile(
    id: J.id(j, ['mentorId']),
    name: name.isEmpty ? J.str(j, ['account', 'email'], 'Mentor') : name,
    userId: J.ref(j, ['userId', 'user']),
    account: J.strOrNull(j, ['account', 'email', 'user.email']),
    branchId: J.ref(j, ['branchId', 'branch']),
    tracks: J.strings(j, ['tracks']),
    isActive: J.boolean(j, ['isActive', 'active'], true),
    assignedStudents: J.integer(j, ['assignedStudents', 'studentsCount']),
  );
}

/// `{id, name, taxId, status, rejectionReason, contract:{contractNumber,
/// agreedCapacity, startDate, endDate, status, statusReason}, storage:{usedBytes,
/// quotaBytes}}`.
Company companyFromJson(Json j) {
  final c = J.child(j, ['contract']);
  return Company(
    id: J.id(j, ['companyId']),
    name: J.str(j, ['name'], 'Company'),
    taxId: J.strOrNull(j, ['taxId']),
    status: J.str(j, ['status']),
    rejectionReason: J.strOrNull(j, ['rejectionReason']),
    contractNumber: J.strOrNull(c, ['contractNumber']),
    agreedCapacity: J.pick(c, ['agreedCapacity']) == null
        ? null
        : J.integer(c, ['agreedCapacity']),
    contractStart: J.date(c, ['startDate']),
    contractEnd: J.date(c, ['endDate']),
    contractStatus: J.strOrNull(c, ['status']),
  );
}

import '../../../../core/network/json.dart';
import '../../domain/entities/placement.dart';
import '../../domain/entities/student_ref.dart';

/// Student embedded under [keys] of [parent]; `studentId` / `student` are
/// often bare id strings.
StudentRef studentRefFromAny(
  Json? parent, [
  List<String> keys = const ['student', 'studentId', 'intern', 'user'],
]) {
  final j = J.child(parent, keys) ?? const <String, dynamic>{};
  return studentRefFromJson(
    j,
    fallbackId: J.ref(parent, ['studentId', 'student', 'intern']) ?? '',
  );
}

StudentRef studentRefFromJson(Json j, {String fallbackId = ''}) {
  final user = J.child(j, ['user', 'userId']) ?? const <String, dynamic>{};
  final rawTrack = J.str(j, ['track', 'trackTitle', 'track.title']);
  var name = J.str(j, ['fullName', 'name']);
  if (name.isEmpty) {
    final f = J.str(j, ['firstName'], J.str(user, ['firstName']));
    final l = J.str(j, ['lastName'], J.str(user, ['lastName']));
    name = '$f $l'.trim();
  }
  if (name.isEmpty) {
    name = J.str(user, [
      'name',
      'email',
    ], J.str(j, ['academicEmail', 'email'], 'Student'));
  }
  final level = J.strOrNull(j, ['level', 'academicLevel', 'year']);
  return StudentRef(
    id: J.ref(j, ['id', '_id']) ?? fallbackId,
    name: name,
    department: J.strOrNull(j, ['department', 'major', 'faculty']),
    level: level == null
        ? null
        : (int.tryParse(level) != null
              ? _ordinalYear(int.parse(level))
              : level),
    avatarUrl:
        J.strOrNull(j, ['avatarUrl', 'avatar', 'photoUrl']) ??
        J.strOrNull(user, ['avatarUrl', 'avatar']),
    universityId: J.strOrNull(j, ['universityId', 'studentNumber', 'code']),
    userId: J.ref(j, ['userId', 'user']),
    track: rawTrack.isEmpty ? null : rawTrack,
    email:
        J.strOrNull(j, ['academicEmail', 'email', 'personalEmail']) ??
        J.strOrNull(user, ['email', 'account']),
    mobile: J.strOrNull(j, ['mobile', 'phone']),
    isAtRisk: J.boolean(j, ['isAtRisk', 'atRisk']),
    atRiskReason: J.strOrNull(j, ['atRiskReason', 'riskReason']),
  );
}

String _ordinalYear(int n) {
  const suffix = {1: 'st', 2: 'nd', 3: 'rd'};
  return '$n${suffix[n] ?? 'th'} Year';
}

Placement placementFromJson(Json j) {
  final company = J.child(j, ['company', 'companyId']);
  final opp = J.child(j, ['opportunity', 'opportunityId']);
  final stats =
      J.child(j, ['stats', 'metrics', 'summary']) ?? const <String, dynamic>{};
  final mentor = J.child(j, ['mentor', 'mentorId']);
  var attendance =
      J.numberOrNull(j, [
        'attendanceRate',
        'attendancePercentage',
        'attendance',
      ]) ??
      J.numberOrNull(stats, ['attendanceRate', 'attendance', 'attendancePct']);
  if (attendance != null && attendance <= 1 && attendance > 0) {
    attendance *= 100;
  }
  final attended =
      J.pick(stats, ['attended', 'attendedSessions', 'present']) ??
      J.pick(j, ['attendedSessions']);
  final totalS =
      J.pick(stats, ['totalSessions', 'sessions']) ??
      J.pick(j, ['totalSessions']);
  final done =
      J.pick(stats, ['completedTasks', 'tasksCompleted', 'deliverablesDone']) ??
      J.pick(j, ['completedTasks']);
  final totalT =
      J.pick(stats, ['totalTasks', 'tasks', 'deliverablesTotal']) ??
      J.pick(j, ['totalTasks']);
  int? toInt(dynamic v) =>
      v is num ? v.round() : (v is String ? int.tryParse(v) : null);
  if (attendance == null &&
      toInt(attended) != null &&
      (toInt(totalS) ?? 0) > 0) {
    attendance = toInt(attended)! * 100 / toInt(totalS)!;
  }
  final student = studentRefFromAny(j);
  String? mentorName;
  if (mentor != null) {
    // Mentor records carry a single `name`; older shapes used first/last.
    final n = J.name(mentor, ['name', 'fullName', 'user.name']);
    mentorName = n.isNotEmpty
        ? n
        : '${J.str(mentor, ['firstName', 'user.firstName'])} ${J.str(mentor, ['lastName', 'user.lastName'])}'
              .trim();
  } else {
    mentorName = J.strOrNull(j, ['mentorName']);
  }
  final supervisor = J.name(j, [
    'supervisorName',
    'supervisor.name',
    'supervisor',
  ]);
  return Placement(
    studentGender: J.str(j, ['student.gender', 'gender', 'student.sex']),
    riskReason: J.strOrNull(j, [
      'atRiskReason',
      'riskReason',
      'student.atRiskReason',
      'studentId.atRiskReason',
    ]),
    branchId: J.strOrNull(j, [
      'branchId',
      'branch.id',
      'branch._id',
      'mentor.branchId',
      'mentorId.branchId',
      'opportunity.branchId',
      'opportunityId.branchId',
    ]),
    supervisorUserId: J.strOrNull(j, [
      'supervisorUserId',
      'supervisor.userId',
      'supervisor.user.id',
      'companyLead.userId',
      'lead.userId',
      'supervisorId',
    ]),
    mentorDisplayName:
        J.strOrNull(j, [
          'mentor.name',
          'mentorId.name',
          'mentor.user.name',
          'mentorName',
        ]) ??
        ((mentorName ?? '').isNotEmpty ? mentorName : null),
    seasonTitle: J.strOrNull(j, [
      'season.title',
      'seasonId.title',
      'seasonTitle',
      'term',
    ]),
    examScore: J.numberOrNull(j, [
      'assessmentScore',
      'examScore',
      'examPercentage',
      'application.examScore',
      'applicationId.examScore',
      'examResult.percentage',
      'examResult.score',
    ]),
    city: _cityOf(j),
    id: J.id(j, ['placementId']),
    student: student,
    status: J.str(j, ['status'], 'Active'),
    companyName: J.name(company, [
      'name',
    ], J.name(j, ['companyName', 'company'])),
    track:
        J.strOrNull(j, ['track', 'trackTitle', 'track.title']) ?? student.track,
    opportunityTitle:
        J.strOrNull(opp, ['title']) ?? J.strOrNull(j, ['opportunityTitle']),
    startDate: J.date(j, ['startDate', 'startsAt']),
    endDate: J.date(j, ['endDate', 'endsAt']),
    attendanceRate: attendance,
    attendedSessions: toInt(attended),
    totalSessions: toInt(totalS),
    deliverablesDone: toInt(done),
    deliverablesTotal: toInt(totalT),
    performanceScore:
        J.numberOrNull(j, [
          'performanceScore',
          'score',
          'evaluation.finalScore',
        ]) ??
        J.numberOrNull(stats, ['performance', 'averageScore']),
    mentorName: mentorName,
    supervisorName: supervisor.isEmpty ? null : supervisor,
    opportunityId: J.ref(j, ['opportunityId', 'opportunity']),
    companyId: J.ref(j, ['companyId', 'company']),
    mentorId: J.ref(j, ['mentorId', 'mentor']),
    seasonId: J.ref(j, ['seasonId', 'season']),
  );
}

String? _cityOf(Json j) {
  for (final k in [
    'company.city',
    'branch.city',
    'company.location',
    'city',
    'location',
  ]) {
    final v = J.strOrNull(j, [k]);
    if (v != null && v.trim().isNotEmpty) return v.trim();
  }
  return null;
}

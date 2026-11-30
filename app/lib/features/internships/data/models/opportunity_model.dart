import '../../../../core/network/json.dart';
import '../../domain/entities/opportunity.dart';

OpportunityTrack opportunityTrackFromJson(Json j) => OpportunityTrack(
  id: J.id(j, ['trackId']),
  mentorId: J.ref(j, ['mentorId', 'mentor']),
  title: J.str(j, ['title', 'name']),
  seats: J.integer(j, ['seats', 'capacity', 'totalSeats']),
  seatsLeft: J.pick(j, ['seatsLeft', 'remainingSeats', 'available']) == null
      ? null
      : J.integer(j, ['seatsLeft', 'remainingSeats', 'available']),
);

/// Parses an object track or a bare string track name (`["Backend"]`).
OpportunityTrack opportunityTrackFromAny(dynamic v) {
  if (v is Map) return opportunityTrackFromJson(J.asJson(v));
  return OpportunityTrack(id: '', title: v?.toString() ?? '');
}

Opportunity opportunityFromJson(Json j) {
  final company = J.child(j, ['company', 'companyId', 'organization']);
  final weeks = J.integer(j, ['durationWeeks', 'weeks']);
  final months = J.integer(j, ['durationMonths', 'months']);
  String? durationText = J.strOrNull(j, ['duration', 'durationText']);
  if (durationText != null && int.tryParse(durationText) != null) {
    durationText = '$durationText weeks';
  }
  durationText ??= months > 0
      ? '$months month${months == 1 ? '' : 's'}'
      : weeks > 0
      ? '$weeks weeks'
      : null;
  return Opportunity(
    id: J.id(j, ['opportunityId']),
    title: J.str(j, ['title', 'name'], 'Internship'),
    // `companyId` / `company` may be a bare id — never show that as the name.
    companyName: J.name(company, [
      'name',
      'title',
    ], J.name(j, ['companyName', 'company.name', 'company'])),
    companyId: J.ref(j, ['companyId', 'company']),
    seasonId: J.ref(j, ['seasonId', 'season']),
    companyLogoUrl:
        J.strOrNull(company, ['logoUrl', 'logo']) ??
        J.strOrNull(j, ['companyLogo']),
    location:
        J.strOrNull(j, [
          'location',
          'city',
          'branch.city',
          'branch.name',
          'governorate',
        ]) ??
        J.strOrNull(company, ['city', 'location']),
    workMode: J.strOrNull(j, [
      'workMode',
      'mode',
      'workplaceType',
      'locationType',
      'attendanceMode',
    ]),
    employmentType: J.strOrNull(j, [
      'employmentType',
      'type',
      'jobType',
      'commitment',
    ]),
    description: J.str(j, ['description', 'about', 'summary']),
    departments: J.strings(j, ['departments', 'eligibleDepartments']),
    requirements: J.strings(j, ['requirements', 'skills', 'requiredSkills']),
    durationText: durationText,
    startDate: J.date(j, ['startDate', 'startsAt', 'start']),
    endDate: J.date(j, ['endDate', 'endsAt', 'end']),
    deadline: J.date(j, [
      'applicationDeadline',
      'deadline',
      'applyBy',
      'closesAt',
    ]),
    createdAt: J.date(j, ['publishedAt', 'createdAt']),
    tracks: J.pick(j, ['tracks']) is List
        ? (J.pick(j, ['tracks']) as List)
              .where((t) => t is Map || (t is String && t.isNotEmpty))
              .map(opportunityTrackFromAny)
              .toList()
        : const [],
    status: J.str(j, ['status']),
    imageUrl: J.strOrNull(j, ['imageUrl', 'coverUrl', 'image', 'banner']),
  );
}

import '../../../../core/network/json.dart';
import '../../../internships/data/models/opportunity_model.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';

Application applicationFromJson(Json j) {
  final oppJson = J.child(j, ['opportunity', 'opportunityId', 'internship']);
  final opp = oppJson == null ? null : opportunityFromJson(oppJson);
  final exam = J.child(j, ['exam', 'examId', 'assessment']);
  final sub = J.child(j, ['examSubmission', 'submission']);
  final interview = J.child(j, ['interview', 'nextInterview']);
  final interviews = J.children(j, ['interviews']);
  final firstInterview =
      interview ?? (interviews.isNotEmpty ? interviews.first : null);
  final track = J.child(j, ['track', 'trackId']);
  return Application(
    id: J.id(j, ['applicationId']),
    status: J.str(j, ['status', 'state'], 'Submitted'),
    opportunity: opp,
    opportunityId: opp?.id ?? J.ref(j, ['opportunityId', 'opportunity']) ?? '',
    title: opp?.title ?? J.str(j, ['opportunityTitle', 'title']),
    companyName: (opp?.companyName.isNotEmpty ?? false)
        ? opp!.companyName
        : J.name(j, ['companyName', 'company.name', 'company']),
    trackTitle:
        J.strOrNull(track, ['title', 'name']) ??
        (J.name(j, ['trackTitle', 'track']).isEmpty
            ? null
            : J.name(j, ['trackTitle', 'track'])),
    trackId: J.ref(j, ['trackId']) ?? J.ref(track, ['id', '_id']),
    studentId: J.ref(j, ['studentId', 'student']),
    createdAt: J.date(j, ['submittedAt', 'appliedAt', 'createdAt']),
    updatedAt: J.date(j, ['updatedAt', 'decidedAt']),
    examId:
        J.ref(exam, ['id', '_id']) ??
        J.ref(j, ['examId']) ??
        J.ref(oppJson, ['examId', 'exam']),
    examScore:
        J.numberOrNull(sub, ['score', 'percentage']) ??
        J.numberOrNull(j, ['examScore', 'score']),
    examCompletedAt:
        J.date(sub, ['submittedAt', 'completedAt']) ??
        J.date(j, ['examCompletedAt']),
    interviewAt:
        J.date(firstInterview, ['scheduledAt', 'startTime', 'date']) ??
        J.date(j, ['interviewAt']),
    offerId: J.ref(j, ['offerId', 'offer']),
  );
}

Offer offerFromJson(Json j) {
  final opp = J.child(j, ['opportunity', 'application.opportunity']);
  return Offer(
    id: J.id(j, ['offerId']),
    status: J.str(j, ['status']),
    applicationId: J.ref(j, ['applicationId', 'application']),
    title: J.str(opp, ['title'], J.str(j, ['title'])),
    companyName: J.str(opp, [
      'company.name',
      'companyName',
    ], J.str(j, ['companyName', 'company.name'])),
    expiresAt: J.date(j, ['expiresAt', 'deadline']),
  );
}

Interview interviewFromJson(Json j) => Interview(
  id: J.id(j, ['interviewId']),
  status: J.str(j, ['status']),
  scheduledAt: J.date(j, ['scheduledAt', 'startTime', 'date']),
  durationMinutes: J.integer(j, ['durationMinutes', 'duration'], 60),
  applicationId: J.ref(j, ['applicationId', 'application']),
  meetingUrl: J.strOrNull(j, ['meetingUrl', 'meetingLink', 'link', 'url']),
  title: J.str(j, ['title', 'application.opportunity.title'], 'Interview'),
  location: J.strOrNull(j, ['location', 'room']),
);

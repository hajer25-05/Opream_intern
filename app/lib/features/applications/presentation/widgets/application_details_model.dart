import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';

/// Exact status match: 'Unconfirmed' / 'PendingConfirmation' must not count.
bool isConfirmedInterview(Interview iv) {
  final s = iv.status.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  return s == 'confirmed' || s == 'accepted';
}

bool isOpenInterview(Interview iv) {
  final s = iv.status.toLowerCase();
  return !(s.contains('cancel') ||
      s.contains('complete') ||
      s.contains('done') ||
      s.contains('noshow'));
}

/// Derived view state for the stepper and the stage cards.
class ApplicationDetailsModel {
  ApplicationDetailsModel({
    required this.reached,
    required this.resultLabel,
    required this.assessmentDone,
    required this.interview,
    required this.interviewAt,
    required this.next,
    required this.offer,
  });

  /// Index of the last reached step (0..3); steps <= reached are blue.
  final int reached;
  final String resultLabel;
  final bool assessmentDone;
  final Interview? interview;
  final DateTime? interviewAt;
  final ApplicationStage? next;
  final Offer? offer;

  factory ApplicationDetailsModel.from(
    Application app,
    List<Interview> interviews,
    List<Offer> offers,
  ) {
    final mine = interviews.where((i) => i.applicationId == app.id).toList()
      ..sort((a, b) {
        final ao = isOpenInterview(a) ? 0 : 1;
        final bo = isOpenInterview(b) ? 0 : 1;
        if (ao != bo) return ao - bo;
        return (b.scheduledAt ?? DateTime(0)).compareTo(
          a.scheduledAt ?? DateTime(0),
        );
      });
    final interview = mine.isEmpty ? null : mine.first;
    final interviewAt = interview?.scheduledAt ?? app.interviewAt;
    final assessmentDone = app.examCompletedAt != null || app.examScore != null;

    Offer? offer;
    for (final o in offers) {
      if ((o.applicationId != null && o.applicationId == app.id) ||
          (app.offerId != null && o.id == app.offerId)) {
        offer = o;
        break;
      }
    }

    final stage = app.stage;
    var reached = stage.index;
    var resultLabel = 'Result';
    if (stage == ApplicationStage.result) {
      switch (app.bucket) {
        case ApplicationBucket.rejected:
          resultLabel = 'Rejected';
          reached = _evidence(assessmentDone, interviewAt);
        case ApplicationBucket.withdrawn:
          resultLabel = 'Withdrawn';
          reached = _evidence(assessmentDone, interviewAt);
        default:
          reached = 3;
      }
    }
    final next = stage == ApplicationStage.result
        ? null
        : ApplicationStage.values[stage.index + 1];
    return ApplicationDetailsModel(
      reached: reached,
      resultLabel: resultLabel,
      assessmentDone: assessmentDone,
      interview: interview,
      interviewAt: interviewAt,
      next: next,
      offer: offer,
    );
  }

  static int _evidence(bool assessmentDone, DateTime? interviewAt) =>
      interviewAt != null ? 2 : (assessmentDone ? 1 : 0);
}

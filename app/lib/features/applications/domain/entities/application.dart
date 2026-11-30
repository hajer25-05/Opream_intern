import '../../../internships/domain/entities/opportunity.dart';

/// High-level stage of an application, used by the 4-step stepper
/// (Application → Assessment → Interview → Result).
enum ApplicationStage { application, assessment, interview, result }

/// Bucketed status used by list tabs/pills.
enum ApplicationBucket { inProgress, pending, accepted, rejected, withdrawn }

class Application {
  Application({
    required this.id,
    required this.status,
    this.opportunity,
    this.opportunityId = '',
    this.title = '',
    this.companyName = '',
    this.trackTitle,
    this.createdAt,
    this.updatedAt,
    this.examId,
    this.examScore,
    this.examCompletedAt,
    this.interviewAt,
    this.offerId,
    this.trackId,
    this.studentId,
  });

  final String id;
  final String status;
  final String? trackId;
  final String? studentId;
  final Opportunity? opportunity;
  final String opportunityId;
  final String title;
  final String companyName;
  final String? trackTitle;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? examId;
  final double? examScore;
  final DateTime? examCompletedAt;
  final DateTime? interviewAt;
  final String? offerId;

  String get _s => status.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');

  ApplicationBucket get bucket {
    final s = _s;
    if (s.contains('reject') ||
        s.contains('declin') ||
        s.contains('notselected')) {
      return ApplicationBucket.rejected;
    }
    if (s.contains('withdraw') ||
        s.contains('cancel') ||
        s.contains('expired')) {
      return ApplicationBucket.withdrawn;
    }
    if (s.contains('accept') ||
        s.contains('placed') ||
        s.contains('offer') ||
        s.contains('hired') ||
        s.contains('admitted') ||
        s.contains('selected')) {
      return ApplicationBucket.accepted;
    }
    if (s == 'submitted' ||
        s.contains('pending') ||
        s == 'new' ||
        s == 'applied') {
      return ApplicationBucket.pending;
    }
    return ApplicationBucket.inProgress;
  }

  bool get isCompleted =>
      bucket == ApplicationBucket.accepted ||
      bucket == ApplicationBucket.rejected ||
      bucket == ApplicationBucket.withdrawn;

  ApplicationStage get stage {
    final s = _s;
    if (isCompleted) return ApplicationStage.result;
    if (s.contains('interview')) return ApplicationStage.interview;
    if (s.contains('exam') ||
        s.contains('assess') ||
        s.contains('test') ||
        s.contains('shortlist') ||
        s.contains('screen')) {
      return ApplicationStage.assessment;
    }
    if (interviewAt != null) return ApplicationStage.interview;
    if (examId != null) return ApplicationStage.assessment;
    return ApplicationStage.application;
  }
}

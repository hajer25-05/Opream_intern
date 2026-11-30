import '../entities/application.dart';
import '../entities/interview.dart';
import '../entities/offer.dart';

abstract interface class ApplicationsRepository {
  Future<List<Application>> getMyApplications();

  Future<void> withdraw(String applicationId);

  Future<List<Offer>> getMyOffers();

  Future<void> acceptOffer(String offerId);

  Future<void> declineOffer(String offerId);

  Future<List<Interview>> getInterviews({String? status});

  Future<void> confirmInterview(String interviewId);

  Future<void> requestReschedule(
    String interviewId,
    DateTime proposedAt,
    String reason,
  );
}

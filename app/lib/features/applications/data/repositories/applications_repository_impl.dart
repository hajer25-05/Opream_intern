import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';
import '../../domain/repositories/applications_repository.dart';
import '../datasources/applications_remote_data_source.dart';

class ApplicationsRepositoryImpl implements ApplicationsRepository {
  ApplicationsRepositoryImpl(this._remote);

  final ApplicationsRemoteDataSource _remote;

  @override
  Future<List<Application>> getMyApplications() => _remote.myApplications();

  @override
  Future<void> withdraw(String applicationId) =>
      _remote.withdraw(applicationId);

  @override
  Future<List<Offer>> getMyOffers() => _remote.myOffers();

  @override
  Future<void> acceptOffer(String offerId) => _remote.acceptOffer(offerId);

  @override
  Future<void> declineOffer(String offerId) => _remote.declineOffer(offerId);

  @override
  Future<List<Interview>> getInterviews({String? status}) =>
      _remote.interviews(status: status);

  @override
  Future<void> confirmInterview(String interviewId) =>
      _remote.confirmInterview(interviewId);

  @override
  Future<void> requestReschedule(
    String interviewId,
    DateTime proposedAt,
    String reason,
  ) => _remote.requestReschedule(interviewId, proposedAt, reason);
}

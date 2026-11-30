import '../repositories/applications_repository.dart';

class DeclineOffer {
  const DeclineOffer(this._repository);

  final ApplicationsRepository _repository;

  Future<void> call(String offerId) => _repository.declineOffer(offerId);
}

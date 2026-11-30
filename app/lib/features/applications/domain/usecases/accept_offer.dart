import '../repositories/applications_repository.dart';

class AcceptOffer {
  const AcceptOffer(this._repository);

  final ApplicationsRepository _repository;

  Future<void> call(String offerId) => _repository.acceptOffer(offerId);
}

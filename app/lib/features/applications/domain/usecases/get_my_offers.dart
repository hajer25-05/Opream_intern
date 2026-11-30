import '../entities/offer.dart';
import '../repositories/applications_repository.dart';

class GetMyOffers {
  const GetMyOffers(this._repository);

  final ApplicationsRepository _repository;

  Future<List<Offer>> call() => _repository.getMyOffers();
}

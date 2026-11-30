import '../entities/season.dart';
import '../repositories/organization_repository.dart';

class GetSeasons {
  const GetSeasons(this._repository);

  final OrganizationRepository _repository;

  Future<List<Season>> call({String? status}) =>
      _repository.getSeasons(status: status);
}

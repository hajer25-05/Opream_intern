import '../entities/placement.dart';
import '../repositories/placements_repository.dart';

class GetPlacement {
  const GetPlacement(this._repository);

  final PlacementsRepository _repository;

  Future<Placement> call(String id) => _repository.getPlacement(id);
}

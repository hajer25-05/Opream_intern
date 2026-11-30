import '../entities/placement.dart';
import '../repositories/placements_repository.dart';

/// The signed-in student's own placements.
class GetMyPlacements {
  const GetMyPlacements(this._repository);

  final PlacementsRepository _repository;

  Future<List<Placement>> call() => _repository.getMyPlacements();
}

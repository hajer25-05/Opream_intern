import '../entities/placement.dart';
import '../repositories/placements_repository.dart';

/// The placements the signed-in mentor supervises (the backend scopes
/// `/api/placements` to the mentor).
class GetMentorPlacements {
  const GetMentorPlacements(this._repository);

  final PlacementsRepository _repository;

  Future<List<Placement>> call({String? status}) =>
      _repository.getPlacements(status: status);
}

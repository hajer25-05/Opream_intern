import '../../domain/entities/placement.dart';
import '../../domain/repositories/placements_repository.dart';
import '../datasources/placements_remote_data_source.dart';

class PlacementsRepositoryImpl implements PlacementsRepository {
  PlacementsRepositoryImpl(this._remote);

  final PlacementsRemoteDataSource _remote;

  @override
  Future<List<Placement>> getMyPlacements() => _remote.myPlacements();

  @override
  Future<List<Placement>> getPlacements({String? status}) =>
      _remote.placements(status: status);

  @override
  Future<Placement> getPlacement(String id) => _remote.placement(id);

  @override
  Future<double?> computeEvaluation(String placementId) =>
      _remote.computeEvaluation(placementId);

  @override
  Future<void> reportViolation(
    String placementId, {
    required String severity,
    required String description,
  }) => _remote.reportViolation(
    placementId,
    severity: severity,
    description: description,
  );
}

import '../entities/placement.dart';

abstract interface class PlacementsRepository {
  /// `GET /api/placements` for a student: their own placements.
  Future<List<Placement>> getMyPlacements();

  /// `GET /api/placements` for a mentor: the placements they supervise.
  Future<List<Placement>> getPlacements({String? status});

  /// `GET /api/placements/:id`.
  Future<Placement> getPlacement(String id);

  /// `POST /api/placements/:id/evaluation/compute`; the computed final score
  /// when the response includes one.
  Future<double?> computeEvaluation(String placementId);

  /// `POST /api/placements/:id/violations`.
  Future<void> reportViolation(
    String placementId, {
    required String severity,
    required String description,
  });
}

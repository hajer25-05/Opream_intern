import '../repositories/placements_repository.dart';

/// Computes a placement's evaluation and sends it for approval. Returns the
/// computed final score when the server reports one.
class ComputeEvaluation {
  const ComputeEvaluation(this._repository);

  final PlacementsRepository _repository;

  Future<double?> call(String placementId) =>
      _repository.computeEvaluation(placementId);
}

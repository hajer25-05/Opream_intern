import '../repositories/placements_repository.dart';

class ReportViolation {
  const ReportViolation(this._repository);

  final PlacementsRepository _repository;

  Future<void> call(
    String placementId, {
    required String severity,
    required String description,
  }) => _repository.reportViolation(
    placementId,
    severity: severity,
    description: description,
  );
}

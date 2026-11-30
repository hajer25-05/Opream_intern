import '../repositories/internships_repository.dart';

class ApplyToOpportunity {
  const ApplyToOpportunity(this._repository);

  final InternshipsRepository _repository;

  Future<void> call(String opportunityId, {String? trackId}) =>
      _repository.apply(opportunityId, trackId: trackId);
}

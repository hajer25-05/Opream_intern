import '../entities/opportunity.dart';
import '../repositories/internships_repository.dart';

class GetOpportunities {
  const GetOpportunities(this._repository);

  final InternshipsRepository _repository;

  Future<List<Opportunity>> call({String? status, String? seasonId}) =>
      _repository.getOpportunities(status: status, seasonId: seasonId);
}

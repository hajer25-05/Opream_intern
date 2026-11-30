import '../entities/opportunity.dart';
import '../repositories/internships_repository.dart';

class GetOpportunity {
  const GetOpportunity(this._repository);

  final InternshipsRepository _repository;

  Future<Opportunity> call(String id) => _repository.getOpportunity(id);
}

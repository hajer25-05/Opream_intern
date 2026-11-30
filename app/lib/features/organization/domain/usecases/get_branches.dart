import '../entities/branch.dart';
import '../repositories/organization_repository.dart';

class GetBranches {
  const GetBranches(this._repository);

  final OrganizationRepository _repository;

  Future<List<Branch>> call({String? companyId}) =>
      _repository.getBranches(companyId: companyId);
}

import '../../domain/entities/branch.dart';
import '../../domain/entities/season.dart';
import '../../domain/repositories/organization_repository.dart';
import '../datasources/organization_remote_data_source.dart';

class OrganizationRepositoryImpl implements OrganizationRepository {
  OrganizationRepositoryImpl(this._remote);

  final OrganizationRemoteDataSource _remote;

  @override
  Future<List<Season>> getSeasons({String? status}) =>
      _remote.seasons(status: status);

  @override
  Future<List<Branch>> getBranches({String? companyId}) =>
      _remote.branches(companyId: companyId);
}

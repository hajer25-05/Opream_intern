import '../entities/branch.dart';
import '../entities/season.dart';

abstract interface class OrganizationRepository {
  /// Seasons, optionally filtered by [status]; role-dependent access.
  Future<List<Season>> getSeasons({String? status});

  /// Company branches. Admin/company only — mentors get 403.
  Future<List<Branch>> getBranches({String? companyId});
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/organization_remote_data_source.dart';
import '../data/repositories/organization_repository_impl.dart';
import '../domain/repositories/organization_repository.dart';
import '../domain/usecases/get_branches.dart';
import '../domain/usecases/get_seasons.dart';

final organizationRemoteDataSourceProvider = Provider(
  (ref) => OrganizationRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final organizationRepositoryProvider = Provider<OrganizationRepository>(
  (ref) => OrganizationRepositoryImpl(
    ref.watch(organizationRemoteDataSourceProvider),
  ),
);

final getSeasonsProvider = Provider(
  (ref) => GetSeasons(ref.watch(organizationRepositoryProvider)),
);
final getBranchesProvider = Provider(
  (ref) => GetBranches(ref.watch(organizationRepositoryProvider)),
);

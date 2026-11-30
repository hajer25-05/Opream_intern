import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/bookmarks_local_data_source.dart';
import '../data/datasources/internships_remote_data_source.dart';
import '../data/repositories/internships_repository_impl.dart';
import '../domain/repositories/internships_repository.dart';
import '../domain/usecases/apply_to_opportunity.dart';
import '../domain/usecases/get_bookmarks.dart';
import '../domain/usecases/get_opportunities.dart';
import '../domain/usecases/get_opportunity.dart';
import '../domain/usecases/toggle_bookmark.dart';

final internshipsRemoteDataSourceProvider = Provider(
  (ref) => InternshipsRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final bookmarksLocalDataSourceProvider = Provider(
  (ref) => BookmarksLocalDataSource(ref.watch(jsonCacheProvider)),
);

final internshipsRepositoryProvider = Provider<InternshipsRepository>(
  (ref) => InternshipsRepositoryImpl(
    ref.watch(internshipsRemoteDataSourceProvider),
    ref.watch(bookmarksLocalDataSourceProvider),
  ),
);

final getOpportunitiesProvider = Provider(
  (ref) => GetOpportunities(ref.watch(internshipsRepositoryProvider)),
);
final getOpportunityProvider = Provider(
  (ref) => GetOpportunity(ref.watch(internshipsRepositoryProvider)),
);
final applyToOpportunityProvider = Provider(
  (ref) => ApplyToOpportunity(ref.watch(internshipsRepositoryProvider)),
);
final getBookmarksProvider = Provider(
  (ref) => GetBookmarks(ref.watch(internshipsRepositoryProvider)),
);
final toggleBookmarkProvider = Provider(
  (ref) => ToggleBookmark(ref.watch(internshipsRepositoryProvider)),
);

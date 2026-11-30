import '../../domain/entities/opportunity.dart';
import '../../domain/repositories/internships_repository.dart';
import '../datasources/bookmarks_local_data_source.dart';
import '../datasources/internships_remote_data_source.dart';

class InternshipsRepositoryImpl implements InternshipsRepository {
  InternshipsRepositoryImpl(this._remote, this._bookmarks);

  final InternshipsRemoteDataSource _remote;
  final BookmarksLocalDataSource _bookmarks;

  @override
  Future<List<Opportunity>> getOpportunities({
    String? status,
    String? seasonId,
  }) => _remote.opportunities(status: status, seasonId: seasonId);

  @override
  Future<Opportunity> getOpportunity(String id) => _remote.opportunity(id);

  @override
  Future<void> apply(String opportunityId, {String? trackId}) =>
      _remote.apply(opportunityId, trackId: trackId);

  @override
  Set<String> getBookmarks() => _bookmarks.read();

  @override
  Future<void> saveBookmarks(Set<String> ids) => _bookmarks.write(ids);
}

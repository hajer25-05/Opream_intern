import '../entities/opportunity.dart';

abstract interface class InternshipsRepository {
  Future<List<Opportunity>> getOpportunities({
    String? status,
    String? seasonId,
  });

  Future<Opportunity> getOpportunity(String id);

  Future<void> apply(String opportunityId, {String? trackId});

  /// Locally saved opportunity ids (no backend endpoint exists for bookmarks).
  Set<String> getBookmarks();

  Future<void> saveBookmarks(Set<String> ids);
}

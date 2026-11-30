import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/internships_di.dart';
import '../../domain/entities/opportunity.dart';

/// Screens `ref.watch` these and `ref.invalidate(...)` them after mutations /
/// on pull-to-refresh.

final opportunitiesProvider = FutureProvider.autoDispose<List<Opportunity>>(
  (ref) => ref.watch(getOpportunitiesProvider)(),
);

final opportunityProvider = FutureProvider.autoDispose
    .family<Opportunity, String>(
      (ref, id) => ref.watch(getOpportunityProvider)(id),
    );

/// Locally persisted bookmarks (no backend endpoint exists for saving
/// opportunities).
class BookmarksController extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.read(getBookmarksProvider)();

  void toggle(String opportunityId) {
    state = ref.read(toggleBookmarkProvider)(state, opportunityId);
  }
}

final bookmarksProvider = NotifierProvider<BookmarksController, Set<String>>(
  BookmarksController.new,
);

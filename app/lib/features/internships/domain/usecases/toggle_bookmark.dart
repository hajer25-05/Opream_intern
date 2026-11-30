import '../repositories/internships_repository.dart';

/// Adds or removes [opportunityId] from [current], persists the result and
/// returns it.
class ToggleBookmark {
  const ToggleBookmark(this._repository);

  final InternshipsRepository _repository;

  Set<String> call(Set<String> current, String opportunityId) {
    final next = {...current};
    if (!next.remove(opportunityId)) next.add(opportunityId);
    _repository.saveBookmarks(next);
    return next;
  }
}

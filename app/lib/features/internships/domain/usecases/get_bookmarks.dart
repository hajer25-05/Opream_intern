import '../repositories/internships_repository.dart';

/// Locally saved opportunity ids.
class GetBookmarks {
  const GetBookmarks(this._repository);

  final InternshipsRepository _repository;

  Set<String> call() => _repository.getBookmarks();
}

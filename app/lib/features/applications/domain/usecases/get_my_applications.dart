import '../entities/application.dart';
import '../repositories/applications_repository.dart';

/// The student's applications, newest first.
class GetMyApplications {
  const GetMyApplications(this._repository);

  final ApplicationsRepository _repository;

  Future<List<Application>> call() async {
    final list = await _repository.getMyApplications();
    list.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    return list;
  }
}

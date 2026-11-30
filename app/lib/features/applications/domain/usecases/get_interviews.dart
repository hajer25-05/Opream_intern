import '../entities/interview.dart';
import '../repositories/applications_repository.dart';

class GetInterviews {
  const GetInterviews(this._repository);

  final ApplicationsRepository _repository;

  Future<List<Interview>> call({String? status}) =>
      _repository.getInterviews(status: status);
}

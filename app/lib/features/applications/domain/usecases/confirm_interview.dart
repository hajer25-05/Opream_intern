import '../repositories/applications_repository.dart';

class ConfirmInterview {
  const ConfirmInterview(this._repository);

  final ApplicationsRepository _repository;

  Future<void> call(String interviewId) =>
      _repository.confirmInterview(interviewId);
}

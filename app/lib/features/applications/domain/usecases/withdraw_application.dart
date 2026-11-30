import '../repositories/applications_repository.dart';

class WithdrawApplication {
  const WithdrawApplication(this._repository);

  final ApplicationsRepository _repository;

  Future<void> call(String applicationId) =>
      _repository.withdraw(applicationId);
}

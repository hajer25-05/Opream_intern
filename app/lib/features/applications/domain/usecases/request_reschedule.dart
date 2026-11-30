import '../repositories/applications_repository.dart';

class RequestReschedule {
  const RequestReschedule(this._repository);

  final ApplicationsRepository _repository;

  Future<void> call(String interviewId, DateTime proposedAt, String reason) =>
      _repository.requestReschedule(interviewId, proposedAt, reason);
}

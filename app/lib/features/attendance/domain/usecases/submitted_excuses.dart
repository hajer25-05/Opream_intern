import '../repositories/attendance_repository.dart';

/// Sessions the student submitted an excuse for on this device.
class GetSubmittedExcuses {
  const GetSubmittedExcuses(this._repository);

  final AttendanceRepository _repository;

  Set<String> call() => _repository.getSubmittedExcuses();
}

class SaveSubmittedExcuses {
  const SaveSubmittedExcuses(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(Set<String> sessionIds) =>
      _repository.saveSubmittedExcuses(sessionIds);
}

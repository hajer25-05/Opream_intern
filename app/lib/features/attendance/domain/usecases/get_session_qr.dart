import '../entities/session_qr_code.dart';
import '../repositories/attendance_repository.dart';

class GetSessionQr {
  const GetSessionQr(this._repository);

  final AttendanceRepository _repository;

  Future<SessionQrCode> call(String sessionId) =>
      _repository.getSessionQr(sessionId);
}

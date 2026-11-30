/// `POST /api/attendance/check-in` input.
class CheckInRequest {
  const CheckInRequest({
    required this.sessionId,
    required this.qrToken,
    required this.isMockLocation,
    required this.deviceId,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  final String sessionId;
  final String qrToken;
  final bool isMockLocation;
  final String deviceId;
  final double? latitude;
  final double? longitude;

  /// GPS accuracy in metres.
  final double? accuracy;
}

/// The check-in recorded by the server.
class CheckInResult {
  const CheckInResult({this.checkInAt, this.isLate = false});

  final DateTime? checkInAt;
  final bool isLate;
}

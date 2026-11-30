/// Branch / geofence values of a session in the shape `POST /api/sessions`
/// takes (`branchId`, `latitude`, `longitude`, `radius`).
class SessionGeofence {
  const SessionGeofence({
    this.branchId,
    this.latitude,
    this.longitude,
    this.radius,
  });

  final String? branchId;
  final double? latitude;
  final double? longitude;

  /// Metres.
  final double? radius;
}

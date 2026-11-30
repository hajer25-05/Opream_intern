/// Company branch with its geofence.
class Branch {
  Branch({
    required this.id,
    required this.name,
    this.companyId,
    this.latitude,
    this.longitude,
    this.geofenceRadius,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String? companyId;
  final double? latitude;
  final double? longitude;

  /// Metres.
  final double? geofenceRadius;
  final bool isActive;

  bool get hasLocation => latitude != null && longitude != null;
}

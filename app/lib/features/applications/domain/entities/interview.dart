class Interview {
  Interview({
    required this.id,
    required this.status,
    this.scheduledAt,
    this.durationMinutes = 60,
    this.applicationId,
    this.meetingUrl,
    this.title = '',
    this.location,
  });

  final String id;
  final String status;
  final DateTime? scheduledAt;
  final int durationMinutes;
  final String? applicationId;
  final String? meetingUrl;
  final String title;
  final String? location;
}

class Offer {
  Offer({
    required this.id,
    required this.status,
    this.applicationId,
    this.title = '',
    this.companyName = '',
    this.expiresAt,
  });

  final String id;
  final String status;
  final String? applicationId;
  final String title;
  final String companyName;
  final DateTime? expiresAt;

  bool get isPending {
    final s = status.toLowerCase();
    return s.contains('pend') ||
        s.contains('sent') ||
        s.contains('open') ||
        s.isEmpty;
  }
}

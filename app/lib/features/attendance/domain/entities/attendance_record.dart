/// One attendance record of a student for one session.
class AttendanceRecord {
  AttendanceRecord({
    required this.id,
    required this.status,
    this.sessionId,
    this.sessionTitle,
    this.date,
    this.checkInAt,
    this.checkOutAt,
  });

  final String id;
  final String status;
  final String? sessionId;
  final String? sessionTitle;
  final DateTime? date;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;

  bool get isPresent {
    final s = status.toLowerCase();
    return s.contains('present') ||
        s.contains('late') ||
        s.contains('attend') ||
        s.contains('excused');
  }
}

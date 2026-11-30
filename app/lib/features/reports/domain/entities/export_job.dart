/// A requested data export (`POST /api/exports`).
class ExportJob {
  const ExportJob({this.status = ''});

  /// Server status, e.g. "Queued", "Ready".
  final String status;

  bool get isReady {
    final s = status.toLowerCase();
    return s.contains('ready') || s.contains('done') || s.contains('complete');
  }
}

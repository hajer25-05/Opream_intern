/// A student's attendance status for one session, as the student screens
/// group it.
enum AttStatus { present, late, absent, excused, pending }

AttStatus attStatusOf(String raw) {
  final s = raw.toLowerCase();
  if (s.contains('late')) return AttStatus.late;
  if (s.contains('excus')) return AttStatus.excused;
  if (s.contains('absent') || s.contains('miss')) return AttStatus.absent;
  if (s.contains('present') || s.contains('attend') || s.contains('checked')) {
    return AttStatus.present;
  }
  return AttStatus.pending;
}

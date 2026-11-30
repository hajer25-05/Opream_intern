import 'package:intl/intl.dart';

import '../../domain/entities/training_session.dart';

// ---------------------------------------------------------------------------
// Time helpers (all relative to the injectable clock).
// ---------------------------------------------------------------------------
DateTime msDay(DateTime d) => DateTime(d.year, d.month, d.day);

bool msSameDay(DateTime? a, DateTime b) => a != null && msDay(a) == msDay(b);

bool msStatusDone(TrainingSession s) {
  final st = s.status.toLowerCase();
  return st.contains('complete') ||
      st.contains('done') ||
      st.contains('closed');
}

DateTime? msEndOf(TrainingSession s) =>
    s.endTime ?? s.startTime?.add(const Duration(hours: 1));

bool msIsUpcoming(TrainingSession s, DateTime now) {
  if (s.isCancelled || msStatusDone(s)) return false;
  final end = msEndOf(s);
  return end == null || end.isAfter(now);
}

bool msIsCompleted(TrainingSession s, DateTime now) =>
    !s.isCancelled && !msIsUpcoming(s, now);

String msDayLabel(DateTime? d, DateTime now) {
  if (d == null) return '';
  final diff = msDay(d).difference(msDay(now)).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  if (diff > 1 && diff < 7) return DateFormat('EEEE').format(d);
  return DateFormat('EEE, MMM d').format(d);
}

String msStartsIn(TrainingSession s, DateTime now) {
  final start = s.startTime;
  if (start == null) return '';
  if (!start.isAfter(now)) {
    final end = msEndOf(s);
    return end == null || end.isAfter(now) ? 'Live now' : 'Ended';
  }
  final diff = start.difference(now);
  if (diff.inMinutes < 60)
    return 'Starts in ${diff.inMinutes < 1 ? 1 : diff.inMinutes} mins';
  if (diff.inHours < 24) return 'Starts in ${diff.inHours} hrs';
  return 'Starts ${msDayLabel(start, now)}';
}

String msFirstName(String name) {
  final p = name.trim().split(RegExp(r'\s+'));
  return p.isEmpty ? name : p.first;
}

/// "Ahmed, Ziad & Sara" / "Ahmed, Ziad & 3 more".
String msJoinNames(List<String> names) {
  if (names.isEmpty) return '';
  if (names.length == 1) return names.first;
  if (names.length <= 3) {
    return '${names.sublist(0, names.length - 1).join(', ')} & ${names.last}';
  }
  return '${names.take(2).join(', ')} & ${names.length - 2} more';
}

bool msLooksVirtual(String v) {
  final l = v.toLowerCase();
  return l.contains('virtual') ||
      l.contains('online') ||
      l.contains('zoom') ||
      l.contains('meet') ||
      l.contains('http');
}

/// Header location: a branch name from the sessions, else the first physical
/// (non-virtual) session location, else the mentor's company.
String? msHeaderLocation(List<TrainingSession> sessions, String? company) {
  for (final s in sessions) {
    final b = s.branchName;
    if (b != null && b.isNotEmpty) return b;
  }
  for (final s in sessions) {
    final l = s.location ?? '';
    if (l.isNotEmpty && !msLooksVirtual(l)) return l;
  }
  return (company ?? '').isEmpty ? null : company;
}

String msTrackChipLabel(String track) =>
    track.toLowerCase().endsWith('track') ? track : '$track Track';

int msAttendeeTotal(TrainingSession s) => s.attendeeCount ?? s.attendees.length;

bool msIsOneOnOne(TrainingSession s) {
  final t = '${s.type ?? ''} ${s.title}'.toLowerCase();
  if (t.contains('1-on-1') || t.contains('1:1') || t.contains('one-on-one'))
    return true;
  return s.attendees.length == 1 || s.attendeeCount == 1;
}

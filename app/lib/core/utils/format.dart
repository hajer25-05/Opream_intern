import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  /// "Dec 12,2026" — the card date style used in the design.
  static String cardDate(DateTime? d) => d == null ? '' : DateFormat('MMM d,y').format(d);

  /// "Apr 15, 2026".
  static String date(DateTime? d) => d == null ? '' : DateFormat('MMM d, y').format(d);

  /// "02:00 PM".
  static String time(DateTime? d) => d == null ? '' : DateFormat('hh:mm a').format(d);

  /// "11:30 AM" (no leading zero).
  static String timeShort(DateTime? d) => d == null ? '' : DateFormat('h:mm a').format(d);

  /// "02:00 PM – 02:45 PM".
  static String timeRange(DateTime? a, DateTime? b) {
    if (a == null) return '';
    if (b == null) return time(a);
    return '${time(a)} – ${time(b)}';
  }

  /// "Today" / "Tomorrow" / weekday name / date.
  static String dayLabel(DateTime? d) {
    if (d == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(d.year, d.month, d.day);
    final diff = that.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 1 && diff < 7) return DateFormat('EEEE').format(d);
    return date(d);
  }

  /// "2 hours ago", "5 min ago", "3 days ago".
  static String ago(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.isNegative) return 'just now';
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    if (diff.inDays < 30) return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    return date(d);
  }

  /// "Starts in 35 mins" / "Starts in 2 hrs" / "Live now".
  static String startsIn(DateTime? start, [DateTime? end]) {
    if (start == null) return '';
    final now = DateTime.now();
    if (start.isBefore(now)) {
      if (end == null || end.isAfter(now)) return 'Live now';
      return 'Ended';
    }
    final diff = start.difference(now);
    if (diff.inMinutes < 60) return 'Starts in ${diff.inMinutes} mins';
    if (diff.inHours < 24) return 'Starts in ${diff.inHours} hrs';
    return 'Starts ${dayLabel(start)}';
  }

  /// "44:14" countdown.
  static String countdown(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  static String percent(num? v, {int digits = 0}) => v == null ? '–' : '${v.toStringAsFixed(digits)}%';
}

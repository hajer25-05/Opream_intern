import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/format.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../domain/entities/placement.dart';

/// Short, human display label for a backend placement status.
String placementStatusLabel(String status) {
  final s = status.trim().toLowerCase();
  if (s.isEmpty || s == 'active') return 'Active';
  if (s.contains('risk')) return 'At risk';
  if (s.contains('complete')) return 'Completed';
  if (s.contains('pending')) return 'Pending';
  if (s.contains('terminat') ||
      s.contains('withdraw') ||
      s.contains('cancel') ||
      s == 'ended') {
    return 'Ended';
  }
  final words = s.replaceAll(RegExp(r'[_\-\s]+'), ' ').trim();
  return words.isEmpty ? 'Active' : words[0].toUpperCase() + words.substring(1);
}

/// Injectable clock (golden tests pin it). Defaults to [DateTime.now].
class DetailsClock extends InheritedWidget {
  const DetailsClock({super.key, required this.now, required super.child});

  final DateTime Function() now;

  static DateTime of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<DetailsClock>()?.now ??
      DateTime.now)();

  @override
  bool updateShouldNotify(DetailsClock old) => old.now != now;
}

/// Week N of M relative to [now] (clock-aware copy of `Placement.weekProgress`).
(int, int)? weekProgress(Placement p, DateTime now) {
  if (p.startDate == null || p.endDate == null) return null;
  final total = (p.endDate!.difference(p.startDate!).inDays / 7).ceil();
  if (total <= 0) return null;
  final w = (now.difference(p.startDate!).inDays / 7).floor() + 1;
  return (w.clamp(1, total), total);
}

/// "2 days ago" relative to [now] (clock-aware copy of `Fmt.ago`).
String agoLabel(DateTime? d, DateTime now) {
  if (d == null) return '';
  final diff = now.difference(d);
  if (diff.isNegative || diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) {
    return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
  }
  if (diff.inDays < 30) {
    return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
  }
  return Fmt.date(d);
}

/// "Today" / "Tomorrow" / weekday / date relative to [now] (copy of `Fmt.dayLabel`).
String dayLabel(DateTime? d, DateTime now) {
  if (d == null) return '';
  final diff = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  if (diff > 1 && diff < 7) return DateFormat('EEEE').format(d);
  return Fmt.date(d);
}

bool isSessionDone(TrainingSession s, DateTime now) {
  final st = s.status.toLowerCase();
  if (st.contains('complete') || st.contains('done') || st.contains('closed')) {
    return true;
  }
  return s.endTime != null && s.endTime!.isBefore(now);
}

/// Lifecycle phase that drives the Internship Pipeline.
enum PlacementPhase { pending, active, completed, ended }

PlacementPhase placementPhaseOf(Placement p, DateTime now) {
  final s = p.status.toLowerCase();
  if (s.contains('complete')) return PlacementPhase.completed;
  if (s.contains('terminat') ||
      s.contains('withdraw') ||
      s.contains('cancel') ||
      s.contains('reject') ||
      s == 'ended') {
    return PlacementPhase.ended;
  }
  if (s.contains('pending') ||
      s.contains('not_started') ||
      s.contains('upcoming') ||
      s.contains('scheduled') ||
      (p.startDate != null && p.startDate!.isAfter(now))) {
    return PlacementPhase.pending;
  }
  return PlacementPhase.active;
}

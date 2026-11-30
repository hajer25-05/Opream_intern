import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../placements/domain/entities/placement.dart';
import '../../domain/entities/mentor_task_entry.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/entities/task_submission.dart';

const kMtAssets = 'assets/figma/mentor_tasks';

// Design tokens (spec: mentor_tasks.md).
const mtPrimary = Color(0xFF1D4DA1);
const mtPrimaryBright = Color(0xFF0050CB);
const mtOnSurface = Color(0xFF191C1D);
const mtOnSurfaceVariant = Color(0xFF424656);
const mtMuted = Color(0xFF5C647A);
const mtIconMuted = Color(0xFF565E74);
const mtOnSecondaryContainer = Color(0xFF131B2E);
const mtSurfaceLow = Color(0xFFF3F4F5);
const mtSurface = Color(0xFFEDEEEF);
const mtSurfaceHigh = Color(0xFFE7E8E9);
const mtSecondaryContainer = Color(0xFFDAE2FD);
const mtError = Color(0xFFBA1A1A);
const mtErrorContainer = Color(0xFFFFDAD6);
const mtOnErrorContainer = Color(0xFF93000A);

const mtCardShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
];

TextStyle mtText(double size, FontWeight w, Color c, {double? lh}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: w,
  color: c,
  height: lh == null ? null : lh / size,
  letterSpacing: 0,
);

/// Clock used for relative dates; overridable so golden tests are stable.
DateTime Function() mentorTasksNow = DateTime.now;

enum TasksTab { pending, assigned, approved }

TasksTab? tasksTabOf(MentorTaskEntry e) {
  final latest = e.latest;
  if (latest == null) return TasksTab.assigned;
  switch (latest.state) {
    case SubmissionState.pendingReview:
      return TasksTab.pending;
    case SubmissionState.approved:
      return TasksTab.approved;
    case SubmissionState.revisionRequested:
    case SubmissionState.missing:
      return TasksTab.assigned;
  }
}

String? mtCityOf(Placement p) => p.city;

String mtAvatarFor(Placement p) {
  final g = p.studentGender.toLowerCase();
  return g.startsWith('f')
      ? '$kMtAssets/avatar_female.png'
      : '$kMtAssets/avatar_male.png';
}

int mtCalendarDaysBetween(DateTime from, DateTime to) => DateTime(
  to.year,
  to.month,
  to.day,
).difference(DateTime(from.year, from.month, from.day)).inDays;

/// "Submitted 2h ago" for recent submissions, otherwise "Today, 09:15 AM" /
/// "Yesterday, 09:15 AM" / "Nov 12, 09:15 AM".
String mtSubmittedLabel(DateTime? d) {
  if (d == null) return 'Submitted';
  final now = mentorTasksNow();
  final diff = now.difference(d);
  if (diff.isNegative || diff.inMinutes < 1) return 'Submitted just now';
  if (diff.inMinutes < 60) return 'Submitted ${diff.inMinutes}m ago';
  if (diff.inHours < 3) return 'Submitted ${diff.inHours}h ago';
  final days = mtCalendarDaysBetween(d, now);
  final time = DateFormat('hh:mm a').format(d);
  if (days == 0) return 'Today, $time';
  if (days == 1) return 'Yesterday, $time';
  return '${DateFormat('MMM d').format(d)}, $time';
}

String mtDeadline(DateTime d) => DateFormat('EEEE, h:mm a').format(d);

String mtDeadlineLong(DateTime d) {
  final days = mtCalendarDaysBetween(mentorTasksNow(), d).abs();
  return days < 7 ? mtDeadline(d) : DateFormat('EEE, MMM d, h:mm a').format(d);
}

int mtOverdueDays(DateTime due) => mtCalendarDaysBetween(due, mentorTasksNow());

bool mtIsOverdue(TaskItem t) =>
    t.dueDate != null && t.dueDate!.isBefore(mentorTasksNow());

String mtNum(num n) =>
    n == n.roundToDouble() ? n.round().toString() : n.toStringAsFixed(1);

/// Figma task-type glyph (asset, exact width, exact height) picked from the
/// task title; null for the generic case.
(String, double, double)? mtTaskIcon(TaskItem t) {
  final words = RegExp(
    r'[a-z]+',
  ).allMatches(t.title.toLowerCase()).map((m) => m.group(0)!).toSet();
  bool any(List<String> k) => k.any(words.contains);
  if (any([
    'figma',
    'design',
    'ui',
    'ux',
    'prototype',
    'wireframe',
    'wireframes',
    'mockup',
  ])) {
    return ('$kMtAssets/task_palette.svg', 13.3, 13.3);
  }
  if (any([
    'data',
    'pandas',
    'eda',
    'analysis',
    'analytics',
    'ml',
    'model',
    'sql',
    'reporting',
    'dashboard',
  ])) {
    return ('$kMtAssets/task_query_stats.svg', 13.3, 14);
  }
  if (any([
    'react',
    'api',
    'code',
    'router',
    'routes',
    'backend',
    'frontend',
    'module',
    'flutter',
    'auth',
    'tests',
  ])) {
    return ('$kMtAssets/task_code.svg', 12, 12);
  }
  return null;
}

class TaskTap extends StatelessWidget {
  const TaskTap({
    super.key,
    required this.color,
    required this.height,
    required this.onTap,
    required this.child,
    this.shadow = false,
  });

  final Color color;

  /// Minimum height; the button grows with the user's text scale.
  final double height;
  final VoidCallback onTap;
  final Widget child;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: color,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: child,
        ),
      ),
    );
    if (!shadow) return button;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: mtCardShadow,
      ),
      child: button,
    );
  }
}

class TaskGrabber extends StatelessWidget {
  const TaskGrabber({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.only(top: 10, bottom: 6),
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: mtSurfaceHigh,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

class TaskPill extends StatelessWidget {
  const TaskPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: mtSecondaryContainer,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(text, style: mtText(11, FontWeight.w500, mtMuted, lh: 14)),
  );
}

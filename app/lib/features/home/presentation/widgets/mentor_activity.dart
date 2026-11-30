import 'package:flutter/material.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../reports/domain/entities/mentor_report_entry.dart';
import 'mentor_home_style.dart';

enum ActivityKind { report, completed }

class ActivityBadge {
  const ActivityBadge(this.label, this.fill, this.text);

  final String label;
  final Color fill;
  final Color text;

  static const submitted = ActivityBadge(
    'submitted',
    kMhSuccessFill,
    AppColors.success,
  );
  static const completed = ActivityBadge(
    'completed',
    kMhSuccessFill,
    AppColors.success,
  );
  static const reviewed = ActivityBadge(
    'reviewed',
    kMhInfoCircle,
    AppColors.primary,
  );
  static const returned = ActivityBadge(
    'returned',
    Color(0x33DC2626),
    AppColors.danger,
  );
}

/// Same wording as [Fmt.ago], but against an injectable clock.
String mentorActivityAgo(DateTime? d, DateTime now) {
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

class MentorActivity {
  const MentorActivity({
    required this.title,
    required this.kind,
    this.at,
    this.dateOnly = false,
    this.badge,
    required this.route,
  });

  final String title;
  final ActivityKind kind;
  final DateTime? at;

  /// True when [at] is only a calendar day (no submission time known), so the
  /// row shows "today"/"yesterday" instead of a misleading "21 hours ago".
  final bool dateOnly;
  final ActivityBadge? badge;
  final String route;

  String timeLabel(DateTime now) {
    final d = at;
    if (d == null || !dateOnly) return mentorActivityAgo(d, now);
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(d.year, d.month, d.day)).inDays;
    if (days <= 0) return 'today';
    if (days == 1) return 'yesterday';
    return mentorActivityAgo(d, now);
  }

  static MentorActivity fromNotification(AppNotification n) {
    final type = n.type.toLowerCase();
    final text = '$type ${n.title}'.toLowerCase();
    final completed = [
      'complet',
      'assess',
      'exam',
      'grade',
      'pass',
    ].any(text.contains);
    ActivityBadge? badge;
    if (type.contains('submit')) {
      badge = ActivityBadge.submitted;
    } else if (type.contains('review') || type.contains('approv')) {
      badge = ActivityBadge.reviewed;
    } else if (type.contains('reject') ||
        type.contains('return') ||
        type.contains('revis')) {
      badge = ActivityBadge.returned;
    } else if (type.contains('complet')) {
      badge = ActivityBadge.completed;
    }
    return MentorActivity(
      title: n.title,
      kind: completed ? ActivityKind.completed : ActivityKind.report,
      at: n.createdAt,
      badge: badge,
      route: Routes.notifications,
    );
  }

  static String studentName(MentorReportEntry e) {
    final fromPlacement = e.placement.student.name.trim();
    return fromPlacement.isNotEmpty ? fromPlacement : e.report.student.name;
  }

  static MentorActivity fromReport(MentorReportEntry e) {
    final r = e.report;
    final status = r.status.toLowerCase();
    final returned =
        status.contains('reject') ||
        status.contains('return') ||
        status.contains('revis');
    final name = studentName(e);
    final String title;
    final ActivityBadge badge;
    if (r.isApproved) {
      title = "$name's daily report was reviewed";
      badge = ActivityBadge.reviewed;
    } else if (returned) {
      title = "$name's daily report was returned";
      badge = ActivityBadge.returned;
    } else {
      title = '$name submitted a daily report';
      badge = ActivityBadge.submitted;
    }
    // Prefer the real submission/update time; the report's `date` is the
    // worked day and usually has no time part.
    final stamped = r.submittedAt;
    return MentorActivity(
      title: title,
      kind: ActivityKind.report,
      at: stamped ?? r.date,
      dateOnly: stamped == null,
      badge: badge,
      route: Routes.mentorStudent(e.placement.id),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Whether a notification already covers this report submission (same
  /// student, same day, a submit/report notification), to avoid duplicates.
  static bool coveredByNotification(
    MentorReportEntry e,
    List<AppNotification> notifications,
  ) {
    final name = studentName(e).trim().toLowerCase();
    if (name.isEmpty) return false;
    final r = e.report;
    if (!r.isPending) return false; // a review/return is new information
    final day = r.submittedAt ?? r.date;
    return notifications.any((n) {
      final text = '${n.type} ${n.title} ${n.body}'.toLowerCase();
      if (!text.contains(name)) return false;
      if (!(text.contains('submit') || text.contains('report'))) return false;
      final at = n.createdAt;
      return day == null || at == null || _sameDay(at, day);
    });
  }
}

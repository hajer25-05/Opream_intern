import 'placement_health.dart';
import 'student_ref.dart';

export 'placement_health.dart';

class Placement {
  Placement({
    required this.id,
    required this.student,
    required this.status,
    this.companyName = '',
    this.track,
    this.opportunityTitle,
    this.startDate,
    this.endDate,
    this.attendanceRate,
    this.attendedSessions,
    this.totalSessions,
    this.deliverablesDone,
    this.deliverablesTotal,
    this.performanceScore,
    this.mentorName,
    this.supervisorName,
    this.opportunityId,
    this.companyId,
    this.mentorId,
    this.seasonId,
    this.studentGender = '',
    this.riskReason,
    this.branchId,
    this.supervisorUserId,
    this.mentorDisplayName,
    this.seasonTitle,
    this.examScore,
    this.city,
  });

  final String id;
  final StudentRef student;

  /// Foreign keys — the API sends these as bare id strings (`companyId`,
  /// `mentorId`, `seasonId`) unless populated.
  final String? companyId;
  final String? mentorId;
  final String? seasonId;
  final String status;
  final String companyName;
  final String? track;
  final String? opportunityTitle;
  final DateTime? startDate;
  final DateTime? endDate;

  /// 0..100
  final double? attendanceRate;
  final int? attendedSessions;
  final int? totalSessions;
  final int? deliverablesDone;
  final int? deliverablesTotal;
  final double? performanceScore;
  final String? mentorName;
  final String? supervisorName;
  final String? opportunityId;

  /// The student's gender as sent by the API, empty when unknown. Picks the
  /// fallback avatar.
  final String studentGender;

  /// Why the placement / student is flagged at risk, when the API says.
  final String? riskReason;

  /// The branch the placement trains at (placement, mentor or opportunity
  /// branch) — reused when the mentor schedules a session.
  final String? branchId;

  /// Login user id of the company supervisor / program lead (escalations).
  final String? supervisorUserId;

  /// Mentor name for display: the populated mentor's name, else
  /// [mentorName]; null when neither is known.
  final String? mentorDisplayName;

  /// Season / term title, when the season is populated.
  final String? seasonTitle;

  /// The student's assessment (exam) score, when the API includes it.
  final double? examScore;

  /// City of the company / branch, when known.
  final String? city;

  bool get isActive {
    final s = status.toLowerCase();
    return s.contains('active') ||
        s.contains('approved') ||
        s.contains('ongoing') ||
        s.contains('progress');
  }

  double get attendance => (attendanceRate ?? 0).clamp(0, 100).toDouble();

  PlacementHealth get health {
    final a = attendanceRate;
    final done = deliverablesDone ?? 0;
    final total = deliverablesTotal ?? 0;
    if (a != null && a < 40) return PlacementHealth.atRisk;
    if (a != null && a >= 90 && (total == 0 || done >= total))
      return PlacementHealth.exemplary;
    if (a != null && a < 60) return PlacementHealth.needsAttention;
    return PlacementHealth.onTrack;
  }

  bool get atRisk => attendanceRate != null && attendanceRate! < 60;

  /// "Week 7 of 12".
  (int week, int totalWeeks)? get weekProgress {
    if (startDate == null || endDate == null) return null;
    final total = (endDate!.difference(startDate!).inDays / 7).ceil();
    if (total <= 0) return null;
    final now = DateTime.now();
    final w = (now.difference(startDate!).inDays / 7).floor() + 1;
    return (w.clamp(1, total), total);
  }
}

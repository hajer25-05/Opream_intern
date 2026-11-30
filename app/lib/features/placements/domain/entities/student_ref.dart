/// A compact student reference embedded in placements, submissions, reports.
class StudentRef {
  StudentRef({
    required this.id,
    required this.name,
    this.department,
    this.level,
    this.avatarUrl,
    this.universityId,
    this.userId,
    this.track,
    this.email,
    this.mobile,
    this.isAtRisk = false,
    this.atRiskReason,
  });

  final String id;
  final String name;
  final String? department;
  final String? level;
  final String? avatarUrl;
  final String? universityId;

  /// Login user id. The admin student record has NO userId (only `hasLogin`),
  /// so this is usually null; message threads need the user id.
  final String? userId;

  /// Student track ("Frontend", "Backend"); empty strings become null.
  final String? track;

  /// `academicEmail` (falls back to `email` / `personalEmail`).
  final String? email;
  final String? mobile;

  /// Student record flags `isAtRisk` / `atRiskReason`.
  final bool isAtRisk;
  final String? atRiskReason;

  String get initials {
    final p = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }

  /// "Computer Science • 4th Year" style subtitle.
  String get subtitle => [
    department,
    level,
  ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
}

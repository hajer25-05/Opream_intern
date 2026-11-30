import 'package:flutter/material.dart';

import '../../../sessions/domain/entities/training_session.dart';
import '../../domain/entities/attendance_roster_entry.dart';

const taInk = Color(0xFF191C1D);
const taMuted = Color(0xFF424656);
const taCardBorder = Color(0x4F1D4DA1); // rgba(29,77,161,0.31)
const taChipBg = Color(0xFFDAE2FD);
const taOnChip = Color(0xFF131B2E);
const taOnContainer = Color(0xFF003FA4);
const taGrey1 = Color(0xFFE7E8E9);
const taGrey2 = Color(0xFFEDEEEF);
const taGrey3 = Color(0xFFF3F4F5);
const taOutline = Color(0xFFC2C6D8);
const taGreen = Color(0xFF006645);
const taPresentBg = Color(0xFFD7F8E7);
const taLiveGreen = Color(0xFF16A34A);
const taLateBg = Color(0xFFFFEFC7);
const taLateFg = Color(0xFF8A5300);
const taLateDot = Color(0xFFF59E0B);
const taAbsentBg = Color(0xFFFFDAD6);
const taDanger = Color(0xFFBA1A1A);

const taMaleAvatar = 'assets/figma/mentor_students/avatar_male.png';
const taFemaleAvatar = 'assets/figma/mentor_students/avatar_female.png';

TextStyle taText(
  double size,
  FontWeight w,
  Color c, {
  double height = 1.21,
  double spacing = 0,
}) => TextStyle(
  fontSize: size,
  fontWeight: w,
  color: c,
  height: height,
  letterSpacing: spacing,
);

BoxDecoration taCardDecoration({Color border = taCardBorder}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: border),
);

String fmtCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final s = (d.inMilliseconds / 1000).ceil();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

String fmtPeriod(Duration d) {
  if (d.inSeconds < 60) return '${d.inSeconds}s';
  if (d.inSeconds % 60 == 0) return '${d.inMinutes} min';
  return fmtCountdown(d);
}

bool isOnlineSession(TrainingSession s) {
  if (s.declaredOnline) return true;
  final loc = (s.location ?? '').toLowerCase();
  return s.meetingUrl != null ||
      loc.contains('virtual') ||
      loc.contains('online');
}

// ---------------------------------------------------------------------------

// Models
// ---------------------------------------------------------------------------

extension AttendanceMarkUi on AttendanceMark {
  String get label => switch (this) {
    AttendanceMark.present => 'Present',
    AttendanceMark.late => 'Late',
    AttendanceMark.absent => 'Absent',
    AttendanceMark.excused => 'Excused',
    AttendanceMark.excusePending => 'Excuse pending',
    AttendanceMark.none => 'Not marked',
  };

  /// Value sent to `POST /api/attendance/manual`.
  String get apiValue => switch (this) {
    AttendanceMark.late => 'Late',
    AttendanceMark.absent => 'Absent',
    AttendanceMark.excused => 'Excused',
    _ => 'Present',
  };

  bool get attended =>
      this == AttendanceMark.present || this == AttendanceMark.late;

  ({Color bg, Color fg, Color dot, Color? border}) get palette =>
      switch (this) {
        AttendanceMark.present => (
          bg: taPresentBg,
          fg: taGreen,
          dot: taGreen,
          border: null,
        ),
        AttendanceMark.late => (
          bg: taLateBg,
          fg: taLateFg,
          dot: taLateDot,
          border: null,
        ),
        AttendanceMark.absent => (
          bg: taAbsentBg,
          fg: taDanger,
          dot: taDanger,
          border: null,
        ),
        AttendanceMark.excused => (
          bg: taGrey1,
          fg: taMuted,
          dot: taMuted,
          border: null,
        ),
        AttendanceMark.excusePending => (
          bg: taChipBg,
          fg: taOnContainer,
          dot: taOnContainer,
          border: null,
        ),
        AttendanceMark.none => (
          bg: Colors.white,
          fg: taMuted,
          dot: taOutline,
          border: taOutline,
        ),
      };
}

import 'package:flutter/material.dart';

import '../../../sessions/domain/entities/date_window.dart';
import '../../domain/entities/placement.dart';

const msAssets = 'assets/figma/mentor_students';

// Design tokens (spec: mentor_students.md).
const msPrimary = Color(0xFF0050CB);
const msSecondary = Color(0xFF565E74);
const msOnSecondaryContainer = Color(0xFF3F465C);
const msError = Color(0xFFBA1A1A);
const msErrorContainer = Color(0xFFFFDAD6);
const msOnErrorContainer = Color(0xFF93000A);
const msSuccess = Color(0xFF006645);
const msSuccessContainer = Color(0xFF6FFBBE);
const msOnSuccessContainer = Color(0xFF002113);
const msPrimaryContainer = Color(0xFFDAE2FD);
const msPrimaryContainerAlt = Color(0xFFDAE1FF);
const msOnPrimaryContainer = Color(0xFF003FA4);
const msOnSurface = Color(0xFF191C1D);
const msOnSurfaceVariant = Color(0xFF424656);
const msOutline = Color(0xFF727687);
const msSurfaceLow = Color(0xFFF3F4F5);
const msSurfaceHigh = Color(0xFFEDEEEF);
const msSearchFill = Color(0x2B4D8DFF);
const msSearchBorder = Color(0x455B5454);
const msSearchHint = Color(0x6B4D8DFF);

const msShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1),
];

TextStyle msText(
  double size,
  FontWeight w,
  Color c, {
  double? lh,
  double ls = 0,
}) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  fontWeight: w,
  color: c,
  height: lh == null ? null : lh / size,
  letterSpacing: ls,
);

enum StudentsFilter { all, atRisk, active, top }

bool isTopPerformer(Placement p) =>
    p.attendance >= 90 || p.health == PlacementHealth.exemplary;

bool inThisWeek(DateTime? d) {
  if (d == null) return false;
  final w = DateWindow.weekOf(DateTime.now());
  return !d.isBefore(w.from) && d.isBefore(w.to);
}

class StatusDot extends StatelessWidget {
  const StatusDot(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

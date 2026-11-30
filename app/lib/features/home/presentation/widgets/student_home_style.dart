import 'package:flutter/material.dart';

const kStudentHomeAssets = 'assets/figma/student_home';

/// Design placeholder logos, rotated per card when the API has no logo URL.
const kStudentHomePlaceholderLogos = [
  '$kStudentHomeAssets/company_logo_tech_solutions.png',
  '$kStudentHomeAssets/company_logo_global_tech.png',
];

const kStudentHomeCardBorder = Color(0x301D4DA1);

TextStyle studentHomeInter(double size, FontWeight weight, Color color) =>
    TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: 0,
      height: 1.21,
    );

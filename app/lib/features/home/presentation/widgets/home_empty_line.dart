import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'student_home_style.dart';

class HomeEmptyLine extends StatelessWidget {
  const HomeEmptyLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 24, 8),
    child: Text(
      text,
      style: studentHomeInter(12, FontWeight.w400, AppColors.textSecondary),
    ),
  );
}

// Cards

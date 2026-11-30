import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

const _kMuted = Color(0x875B5454); // #5B5454 @ 53%

class ForgotTitle extends StatelessWidget {
  const ForgotTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        height: 1.21,
        letterSpacing: 0,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    ),
  );
}

class ForgotSubtitle extends StatelessWidget {
  const ForgotSubtitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        height: 1.21,
        letterSpacing: 0,
        fontSize: 16,
        color: _kMuted,
      ),
    ),
  );
}

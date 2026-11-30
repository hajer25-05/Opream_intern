import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// "Need account activation? Check your academic email." The whole row is one
/// tap target (41 px tall) that opens the activation screen.
class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _gutter = 16.0;
  static const _span = TextSpan(
    style: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.textDark,
      height: 1.21,
    ),
    children: [
      TextSpan(text: 'Need account activation? '),
      TextSpan(
        text: 'Check your academic email.',
        style: TextStyle(color: AppColors.primary),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    // Inter renders a few % wider in Flutter than in Figma, so at 390 px the
    // one-line footer would overshoot the 16 px gutters. Shrink it slightly to
    // keep one line; if that needs more than 10 %, wrap (centred) instead.
    // (Measured from the screen width: no LayoutBuilder, because the parent
    // SliverFillRemaining asks for intrinsic heights.)
    final available = MediaQuery.sizeOf(context).width - 2 * _gutter;
    final painter = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: const [_span],
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();

    final Widget text = width > available && width <= available * 1.1
        ? const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(_span, maxLines: 1, softWrap: false),
          )
        : const Text.rich(_span, textAlign: TextAlign.center);

    return Semantics(
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _gutter,
            vertical: 12,
          ),
          child: text,
        ),
      ),
    );
  }
}

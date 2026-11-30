import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// "Forgot password?" link under the login button.
class ForgotPasswordLink extends StatelessWidget {
  const ForgotPasswordLink({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      // Text top sits on the button bottom and its end edge on the
      // gutter; the 44 px tall hit area extends into the empty space below.
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(48, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          alignment: AlignmentDirectional.topEnd,
          foregroundColor: AppColors.primary,
          // styleFrom replaces the theme's style, so keep its Inter family.
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.21,
            letterSpacing: 0,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: const Text('Forgot password?'),
      ),
    );
  }
}

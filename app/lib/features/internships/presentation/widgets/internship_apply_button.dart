import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Bottom CTA of the internship detail screen. Kept as a [FilledButton]
/// (tests read its `onPressed`); while [busy] the fill stays primary.
class InternshipApplyButton extends StatelessWidget {
  const InternshipApplyButton({
    super.key,
    this.label = '',
    this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 53,
    width: double.infinity,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: busy
            ? AppColors.primary
            : AppColors.primaryA50,
        disabledForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : Text(
              label,
              style: const TextStyle(
                height: 1.21,
                letterSpacing: 0,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
    ),
  );
}

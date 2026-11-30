import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// "Link expired or invalid?" explanation; pops true when the user wants a new link.
class ExpiredLinkDialog extends StatelessWidget {
  const ExpiredLinkDialog({super.key});

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: const Text(
        'Link expired or invalid?',
        style: TextStyle(
          letterSpacing: 0,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
      content: const Text(
        'Password reset links expire after a short time and can only be used once. '
        'Enter your academic email and request a new link — any older link stops working.',
        style: TextStyle(
          letterSpacing: 0,
          fontSize: 14,
          height: 1.4,
          color: AppColors.textSecondary,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text(
            'Close',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Send new link'),
        ),
      ],
    );
  }
}

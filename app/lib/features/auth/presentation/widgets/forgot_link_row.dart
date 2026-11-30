import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icon.dart';

const _kAssets = 'assets/figma/forgot_password';

class ForgotLinkRow extends StatelessWidget {
  const ForgotLinkRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        // 12 + 24 + 12 = 48 dp minimum tap target.
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FigmaIcon('$_kAssets/arrow_left.svg', width: 24, height: 24),
            Text(
              label,
              style: const TextStyle(
                height: 1.21,
                letterSpacing: 0,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

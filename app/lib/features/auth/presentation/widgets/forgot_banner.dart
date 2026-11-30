import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

const _kBannerBg = Color(0x421D4DA1); // #1D4DA1 @ 26%

class ForgotBanner extends StatelessWidget {
  const ForgotBanner({super.key, required this.text, this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: _kBannerBg,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 43),
            alignment: Alignment.center,
            // 11.5 + 19.36 + 11.5 < 43, so a single line is exactly 43 px
            // tall (minHeight) and longer text grows naturally.
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11.5),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                height: 1.21,
                letterSpacing: 0,
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

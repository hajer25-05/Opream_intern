import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';

const _kBannerBody = Color(0x8A5B5454);
const _kError = Color(0xFFDC2626);
const _kErrorSurface = Color(0x33DC2626);
const _kAssets = 'assets/figma/activate';

class ActivationErrorBanner extends StatelessWidget {
  const ActivationErrorBanner({super.key, required this.isReset});

  final bool isReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 108),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: _kErrorSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(0, 9, 0, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.only(start: 11, end: 11),
            child: Row(
              children: [
                FigmaIcon(
                  '$_kAssets/warning_triangle.svg',
                  width: 25,
                  height: 25,
                ),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Link Expired or invalid',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _kError,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              isReset
                  ? 'Please request a fresh password reset link from the login screen.\nReset links expire after 60 minutes.'
                  : 'Please contact your college placement coordinator for a fresh activation link if this verification the token lasts 24 hours.\nand the token expired after 60 minutes',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: _kBannerBody),
            ),
          ),
        ],
      ),
    );
  }
}

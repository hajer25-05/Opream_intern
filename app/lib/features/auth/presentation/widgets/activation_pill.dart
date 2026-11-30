import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';

const _kSuccessSurface = Color(0x4D16A34A);
const _kSuccess50 = Color(0x8016A34A);
const _kAssets = 'assets/figma/activate';

class ActivationPill extends StatelessWidget {
  const ActivationPill({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _kSuccessSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const FigmaIcon('$_kAssets/check_ring.svg', width: 24, height: 24),
          const SizedBox(width: 4),
          Flexible(
            // Scales down on narrow screens instead of cutting off "Setup".
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: const TextStyle(fontSize: 12, color: _kSuccess50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

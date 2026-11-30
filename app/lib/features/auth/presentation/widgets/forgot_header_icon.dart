import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';

const _kAssets = 'assets/figma/forgot_password';

/// Figma "close_ring_broken_line" (56:821): open ring + X, 25x25 in a 50x50 box.
class ForgotHeaderIcon extends StatelessWidget {
  const ForgotHeaderIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Center(
        child: Container(
          width: 25,
          height: 25,
          color: Colors.white,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                left: 8.775,
                top: 8.775,
                child: FigmaIcon(
                  '$_kAssets/close_ring_stroke_a.svg',
                  width: 7.45,
                  height: 7.45,
                ),
              ),
              Positioned(
                left: 8.775,
                top: 8.775,
                child: Transform.flip(
                  flipX: true,
                  child: const FigmaIcon(
                    '$_kAssets/close_ring_stroke_b.svg',
                    width: 7.45,
                    height: 7.45,
                  ),
                ),
              ),
              Center(
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: const FigmaIcon(
                    '$_kAssets/close_ring_circle.svg',
                    width: 18,
                    height: 17.868,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

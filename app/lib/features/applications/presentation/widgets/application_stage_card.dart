import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'application_stage_tile.dart';

/// Card with only a 1px bottom border that curves up at the radius-20
/// corners (CSS "border-bottom" on a rounded box).
class StageCard extends StatelessWidget {
  const StageCard({
    super.key,
    required this.header,
    required this.tile,
    this.footer,
  });

  final String header;
  final StageTile tile;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
    child: CustomPaint(
      painter: const _BottomArcBorderPainter(
        color: AppColors.primaryA35,
        radius: 20,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 116),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: 13, bottom: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 18),
                child: Text(
                  header,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 23, end: 22),
                child: tile,
              ),
              if (footer != null) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 23, end: 22),
                  child: footer,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _BottomArcBorderPainter extends CustomPainter {
  const _BottomArcBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    // CSS tapers a bottom-only border to zero width along the corner arcs:
    // the stroke climbs almost the whole quarter arc while fading out.
    const sweep = 85 * math.pi / 180;
    final r = radius - 0.5;
    final bottom = size.height - 0.5;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(radius, bottom),
      Offset(size.width - radius, bottom),
      Paint()
        ..color = color
        ..strokeWidth = 1,
    );

    final fade = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [color, color, color.withValues(alpha: 0)],
      stops: const [0, 0.2, 1],
    );
    final left = Rect.fromCircle(center: Offset(radius, bottom - r), radius: r);
    final right = Rect.fromCircle(
      center: Offset(size.width - radius, bottom - r),
      radius: r,
    );
    // Gradient spans the lower half of each circle (bottom → arc top).
    final band = Rect.fromLTRB(0, bottom - r, size.width, bottom + 0.5);
    stroke.shader = fade.createShader(band);
    canvas.drawPath(
      Path()
        ..addArc(left, math.pi / 2, sweep)
        ..addArc(right, math.pi / 2, -sweep),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_BottomArcBorderPainter old) =>
      old.color != color || old.radius != radius;
}

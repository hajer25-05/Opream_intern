import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'take_attendance_tokens.dart';
import 'take_attendance_qr_token.dart';
import 'take_attendance_ticker.dart';

class TakeAttendanceQrCountdown extends StatelessWidget {
  const TakeAttendanceQrCountdown({
    super.key,
    required this.token,
    required this.busy,
    required this.clock,
  });

  final TakeAttendanceQrToken token;
  final bool busy;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return TakeAttendanceTicker(
      enabled: !busy,
      builder: (_) {
        final remaining = token.rotateAt.difference(clock());
        final fraction =
            (remaining.inMilliseconds / token.period.inMilliseconds)
                .clamp(0.0, 1.0)
                .toDouble();
        return Row(
          children: [
            _CountdownRing(fraction: fraction, busy: busy),
            const SizedBox(width: 10),
            Expanded(
              child: busy
                  ? Text(
                      'Refreshing code…',
                      style: taText(14, FontWeight.w500, taMuted),
                    )
                  : Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: token.periodKnown
                                ? 'Refreshes in '
                                : 'Expires in ',
                          ),
                          TextSpan(
                            text: fmtCountdown(remaining),
                            style: taText(14, FontWeight.w700, taInk).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      style: taText(14, FontWeight.w500, taMuted),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({required this.fraction, this.busy = false});

  final double fraction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: busy
          ? const Padding(
              padding: EdgeInsets.all(3),
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.primary,
              ),
            )
          : CustomPaint(painter: _RingPainter(fraction)),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = taGrey1,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * fraction,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = fraction < 0.2 ? taLateDot : AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

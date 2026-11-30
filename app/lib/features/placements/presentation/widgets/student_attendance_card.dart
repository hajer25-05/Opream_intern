import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/placement.dart';
import 'student_details_tokens.dart';
import 'student_details_helpers.dart';

class StudentAttendanceCard extends StatelessWidget {
  const StudentAttendanceCard({
    super.key,
    required this.attended,
    required this.total,
    required this.loading,
    required this.placement,
  });

  final int? attended;
  final int? total;
  final bool loading;
  final Placement placement;

  @override
  Widget build(BuildContext context) {
    final hasData = (total ?? 0) > 0;
    final rate = hasData ? (attended ?? 0) / total! : null;
    final atRisk = rate != null && rate < 0.6;
    final status = placementStatusLabel(placement.status);
    final active = status == 'Active';
    final Color footerColor;
    final String footerText;
    if (!hasData) {
      footerColor = sdOutline;
      footerText = loading ? 'Loading…' : 'No sessions yet';
    } else if (atRisk) {
      footerColor = sdError;
      footerText = 'At risk';
    } else {
      footerColor = active ? sdSuccess : sdOutline;
      footerText = status;
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: sdCardDecoration,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Attendance',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sdText(
                      14,
                      FontWeight.w600,
                      sdOnSurface,
                      height: 20 / 14,
                    ),
                  ),
                ),
                const FigmaIcon('$sdAssets/attendance.svg'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Ring(
                  value: rate ?? 0,
                  label: rate == null ? '–' : '${(rate * 100).round()}%',
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.topStart,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            hasData ? '${attended ?? 0}' : '0',
                            style: sdText(
                              18,
                              FontWeight.w700,
                              sdPrimary,
                              height: 24 / 18,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '/ ${total ?? 0}',
                            softWrap: false,
                            style: sdText(
                              13,
                              FontWeight.w400,
                              sdSecondary,
                              height: 18 / 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                if (atRisk)
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 12,
                    color: sdError,
                  )
                else
                  FigmaIcon(
                    '$sdAssets/shield_check.svg',
                    color: footerColor == sdSuccess ? null : footerColor,
                  ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    footerText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sdText(
                      11,
                      FontWeight.w500,
                      footerColor,
                      height: 14 / 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.label});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    height: 56,
    child: CustomPaint(
      painter: _RingPainter(value.clamp(0, 1).toDouble()),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: sdText(18, FontWeight.w700, sdOnSurface, height: 24 / 18),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);

  final double value;

  static const _stroke = 5.44;
  static const _radius = 24.76;

  @override
  void paint(Canvas canvas, Size size) {
    final arcRect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: _radius,
    );
    final track = Paint()
      ..color = sdTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, track);
    if (value <= 0) return;
    final fg = Paint()
      ..color = sdPrimary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _stroke;
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * value, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

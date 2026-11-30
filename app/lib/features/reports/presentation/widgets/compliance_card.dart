import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'report_view_models.dart';
import 'reports_tokens.dart';

class ComplianceCard extends StatelessWidget {
  const ComplianceCard({
    super.key,
    required this.bars,
    required this.loading,
    required this.failed,
    required this.currentWeekStart,
  });

  final List<WeekBar> bars;
  final bool loading;
  final bool failed;
  final DateTime currentWeekStart;

  /// Tallest bar (100%): bars area 144 − top pad 8 − labels 40 − gap 8.
  static const _maxBar = 88.0;

  @override
  Widget build(BuildContext context) {
    final avg = bars.isEmpty
        ? null
        : bars.map((b) => b.pct).reduce((a, b) => a + b) / bars.length;
    return Container(
      decoration: kRpCard,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header row, 46 tall: 22 + 4 + 18 + 2.
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          'Attendance & Compliance',
                          maxLines: 1,
                          style: rpText(
                            16,
                            FontWeight.w600,
                            kRpOnSurface,
                            lh: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Weekly presence audit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: rpText(
                          13,
                          FontWeight.w400,
                          kRpOnSurfaceVariant,
                          lh: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: const BoxDecoration(
                  color: kRpSuccessContainer,
                  borderRadius: BorderRadius.all(Radius.circular(9999)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FigmaIcon(
                      '$kRpAsset/check_circle_outline.svg',
                      width: 11.667,
                      height: 11.667,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Target: ${rpNum(kRpTarget)}%',
                      style: rpText(11, FontWeight.w500, kRpSuccess, lh: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 198,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: kRpSurfaceLow,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 144, child: _chartArea()),
                const SizedBox(height: 4 + 12),
                SizedBox(
                  height: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _legend(kRpBrand, ' Active'),
                      const SizedBox(width: 4),
                      Flexible(child: _legend(kRpError, 'Under Threshold')),
                      const SizedBox(width: 4),
                      Text(
                        avg == null
                            ? 'Avg: –'
                            : 'Avg: ${avg.toStringAsFixed(1)}%',
                        maxLines: 1,
                        style: rpText(
                          11,
                          FontWeight.w500,
                          kRpOnSurface,
                          lh: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? get _best {
    final ok = bars
        .where((b) => b.pct >= kRpTarget && b.weekStart != currentWeekStart)
        .map((b) => b.pct);
    return ok.isEmpty ? null : ok.reduce(math.max);
  }

  /// Label colours/weights per the exact spec section 8 (85% / 78% / 88% / 82%).
  ({Color bar, Color pct, Color week, FontWeight pctW, FontWeight weekW})
  _style(WeekBar b) {
    if (b.pct < kRpTarget) {
      return (
        bar: kRpError,
        pct: kRpError,
        week: kRpOnSurface,
        pctW: FontWeight.w600,
        weekW: FontWeight.w600,
      );
    }
    if (b.weekStart == currentWeekStart) {
      return (
        bar: kRpBrand,
        pct: kRpBrand,
        week: kRpBrand,
        pctW: FontWeight.w700,
        weekW: FontWeight.w700,
      );
    }
    if (b.pct == _best) {
      return (
        bar: kRpSuccess,
        pct: kRpSuccess,
        week: kRpOnSurfaceVariant,
        pctW: FontWeight.w600,
        weekW: FontWeight.w500,
      );
    }
    return (
      bar: kRpBrand.withValues(alpha: 0.35),
      pct: kRpOnSurfaceVariant,
      week: kRpOnSurfaceVariant,
      pctW: FontWeight.w500,
      weekW: FontWeight.w500,
    );
  }

  Widget _legend(Color c, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: rpText(11, FontWeight.w500, kRpOnSurfaceVariant, lh: 14),
        ),
      ),
    ],
  );

  /// One chart column: bar, 8, % label (14), 8 + 4, week label (14).
  Widget _column(WeekBar b) {
    final s = _style(b);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: math.max(2.0, _maxBar * b.pct.clamp(0, 100) / 100),
          decoration: BoxDecoration(
            color: s.bar,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${b.pct.round()}%',
          maxLines: 1,
          textAlign: TextAlign.center,
          style: rpText(11, s.pctW, s.pct, lh: 14),
        ),
        const SizedBox(height: 8 + 4),
        Text(
          'Wk ${b.week}',
          maxLines: 1,
          textAlign: TextAlign.center,
          style: rpText(11, s.weekW, s.week, lh: 14),
        ),
      ],
    );
  }

  Widget _chartArea() {
    if (bars.isEmpty) {
      return Center(
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: kRpBrand,
                ),
              )
            : Text(
                failed
                    ? 'Attendance could not be loaded.\nPull down to retry.'
                    : 'No attendance recorded yet\nfor this cycle.',
                textAlign: TextAlign.center,
                style: rpText(13, FontWeight.w400, kRpOnSurfaceVariant, lh: 18),
              ),
      );
    }
    // Bars area 144: padding L8 R8 T8 B0, columns gap 12, bottom-aligned.
    // The bar baseline sits labels (14 + 12 + 14) + gap 8 above the bottom.
    const baseline = 14 + 12 + 14 + 8.0;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _TargetLinePainter(
              y: 144 - baseline - _maxBar * kRpTarget / 100,
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, b) in bars.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: _column(b)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TargetLinePainter extends CustomPainter {
  const _TargetLinePainter({required this.y});

  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kRpSuccess.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_TargetLinePainter old) => old.y != y;
}

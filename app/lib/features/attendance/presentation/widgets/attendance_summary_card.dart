import 'package:flutter/material.dart';

import '../../domain/entities/attendance_overview.dart';
import 'attendance_primitives.dart';
import 'student_attendance_common.dart';

class AttendanceSummaryCard extends StatelessWidget {
  const AttendanceSummaryCard({super.key, required this.overview});

  final AttendanceOverview overview;

  @override
  Widget build(BuildContext context) {
    final o = overview;
    final rate = o.rate;
    return AttBordered(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ATTENDANCE RATE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: kAttSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rate == null ? '–' : '${rate.round()}%',
                      style: TextStyle(
                        fontSize: 36,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: o.atRisk ? kAttRed : kAttPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o.counted == 0
                          ? 'No sessions counted yet'
                          : '${o.attended} of ${o.counted} sessions attended',
                      style: const TextStyle(fontSize: 13, color: kAttMuted),
                    ),
                  ],
                ),
              ),
              if (rate != null)
                o.atRisk
                    ? const AttPill(
                        label: 'At risk',
                        fg: kAttRed,
                        bg: kAttRedBg,
                        icon: Icons.error_outline_rounded,
                      )
                    : const AttPill(
                        label: 'On track',
                        fg: kAttGreen,
                        bg: kAttGreenBg,
                        icon: Icons.trending_up_rounded,
                      ),
            ],
          ),
          const SizedBox(height: 16),
          _ThresholdBar(rate: rate ?? 0, atRisk: o.atRisk),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Present',
                  value: o.present,
                  color: kAttGreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(label: 'Late', value: o.late, color: kAttAmber),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(label: 'Absent', value: o.absent, color: kAttRed),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                  label: 'Excused',
                  value: o.excused,
                  color: kAttPrimary,
                ),
              ),
            ],
          ),
          if (o.atRisk) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x66FFDAD6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: kAttRed),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "You're below the 75% minimum. Missing more sessions can affect your evaluation — "
                      'submit an excuse if you can\'t attend.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: Color(0xFF93000A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ThresholdBar extends StatelessWidget {
  const _ThresholdBar({required this.rate, required this.atRisk});

  final double rate;
  final bool atRisk;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      final tickX = w * kAttendanceThreshold / 100;
      const labelW = 64.0;
      return SizedBox(
        height: 34,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 4,
              left: 0,
              right: 0,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: kAttTrack,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 0,
              child: Container(
                width: w * (rate.clamp(0, 100) / 100),
                height: 8,
                decoration: BoxDecoration(
                  color: atRisk ? kAttRed : kAttPrimary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: tickX - 1,
              child: Container(
                width: 2,
                height: 16,
                decoration: BoxDecoration(
                  color: kAttInk,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            Positioned(
              top: 19,
              left: (tickX - labelW / 2).clamp(0, w - labelW),
              width: labelW,
              child: const Text(
                '75% min',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: kAttSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: kAttPanel,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: kAttMuted),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/placement.dart';
import 'students_tokens.dart';

class StudentsStatsRibbon extends StatelessWidget {
  const StudentsStatsRibbon({
    super.key,
    required this.placements,
    required this.loggedThisWeek,
  });

  final List<Placement>? placements;
  final int? loggedThisWeek;

  @override
  Widget build(BuildContext context) {
    final list = placements;
    final rated = list?.where((p) => p.attendanceRate != null).toList();
    final avg = (rated == null || rated.isEmpty)
        ? null
        : rated.map((p) => p.attendance).reduce((a, b) => a + b) / rated.length;
    final value = msText(18, FontWeight.w600, msOnSurface, lh: 24);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: msShadow,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatCol(
              label: 'ASSIGNED',
              first: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(list == null ? '–' : '${list.length}', style: value),
                  if (list != null) ...[
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Text(
                        'Active',
                        style: msText(11, FontWeight.w600, msSuccess, lh: 14),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _StatCol(
              label: 'AVG. ATTEND.',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    avg == null ? '–' : '${avg.round()}%',
                    style: value.copyWith(color: msPrimary),
                  ),
                  if (avg != null) ...[
                    const SizedBox(width: 4),
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: FigmaIcon(
                        '$msAssets/trending_up.svg',
                        width: 11.667,
                        height: 7,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _StatCol(
              label: 'WEEKLY LOGS',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (list == null || loggedThisWeek == null)
                    Text('–', style: value)
                  else ...[
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${loggedThisWeek!.clamp(0, list.length)}',
                          ),
                          TextSpan(
                            text: '/${list.length}',
                            style: const TextStyle(color: msSecondary),
                          ),
                        ],
                      ),
                      style: value,
                    ),
                    const SizedBox(width: 4),
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: StatusDot(msSuccess),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol({
    required this.label,
    required this.child,
    this.first = false,
  });

  final String label;
  final Widget child;
  final bool first;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: first
          ? null
          : const BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: msSurfaceHigh),
              ),
            ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: msText(11, FontWeight.w500, msSecondary, lh: 14, ls: -0.275),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 24,
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'report_view_models.dart';
import 'reports_tokens.dart';

/// Bottom-sheet body listing the academic cycles to choose from.
class CycleSheet extends StatelessWidget {
  const CycleSheet({
    super.key,
    required this.cycles,
    required this.current,
    required this.now,
    required this.onSelected,
  });

  final List<ReportCycle> cycles;
  final ReportCycle current;
  final DateTime now;
  final ValueChanged<ReportCycle> onSelected;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
          child: Text(
            'Academic cycle',
            style: rpText(16, FontWeight.w600, kRpOnSurface, lh: 24),
          ),
        ),
        for (final c in cycles)
          ListTile(
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: 20,
            ),
            leading: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kRpPrimaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const FigmaIcon(
                '$kRpAsset/calendar.svg',
                width: 15,
                height: 16.667,
              ),
            ),
            title: Text(
              c.title,
              style: rpText(14, FontWeight.w600, kRpOnSurface, lh: 20),
            ),
            subtitle: Text(
              '${DateFormat('MMM y').format(c.start)} – ${DateFormat('MMM y').format(c.end.subtract(const Duration(days: 1)))}'
              '${c.isCurrentAt(now) ? ' · Current' : ''}',
              style: rpText(12, FontWeight.w400, kRpOnSurfaceVariant, lh: 16),
            ),
            trailing: c == current
                ? const Icon(Icons.check_rounded, color: kRpBrand)
                : null,
            onTap: () => onSelected(c),
          ),
        const SizedBox(height: 8),
      ],
    ),
  );
}

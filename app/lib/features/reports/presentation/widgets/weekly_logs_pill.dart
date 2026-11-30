import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'reports_tokens.dart';

class WeeklyLogsPill extends StatelessWidget {
  const WeeklyLogsPill({super.key, required this.count, required this.onTap});

  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: true,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: const BoxDecoration(
          color: kRpBrand,
          borderRadius: BorderRadius.all(Radius.circular(9999)),
          boxShadow: kRpShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FigmaIcon(
              '$kRpAsset/weekly_logs.svg',
              width: 13.5,
              height: 15,
            ),
            const SizedBox(width: 6),
            Text(
              'Weekly Logs',
              style: rpText(14, FontWeight.w600, Colors.white, lh: 20),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                height: 14,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0x33FFFFFF),
                  borderRadius: BorderRadius.all(Radius.circular(9999)),
                ),
                child: Text(
                  '$count',
                  style: rpText(11, FontWeight.w500, Colors.white, lh: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

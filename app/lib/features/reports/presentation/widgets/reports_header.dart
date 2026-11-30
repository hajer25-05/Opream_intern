import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'reports_tokens.dart';

class ReportsHeader extends StatelessWidget {
  const ReportsHeader({
    super.key,
    required this.greeting,
    required this.onBell,
  });

  final String greeting;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 24, end: 25),
    // Not centred in Figma: bell top y62, text top y68 (6 lower), so the
    // row is 25 tall and the toolbar follows 1 px below the bell.
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              greeting,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: rpText(16, FontWeight.w600, Colors.black, lh: 19.36),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: 'Notifications',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBell,
            child: const FigmaIcon('$kRpAsset/bell.svg', width: 24, height: 24),
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'students_tokens.dart';

class StudentsHeader extends StatelessWidget {
  const StudentsHeader({
    super.key,
    required this.greeting,
    required this.onBell,
  });

  final String greeting;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 16, end: 33),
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
              style: msText(16, FontWeight.w600, Colors.black),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Notifications',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBell,
            child: const FigmaIcon('$msAssets/bell.svg', width: 24, height: 24),
          ),
        ),
      ],
    ),
  );
}

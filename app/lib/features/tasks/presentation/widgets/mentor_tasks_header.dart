import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'mentor_tasks_common.dart';

class MentorTasksHeader extends StatelessWidget {
  const MentorTasksHeader({
    super.key,
    required this.greeting,
    required this.onBell,
  });

  final String greeting;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) => Padding(
    // Bell box top sits right under the status bar (y62); the greeting
    // box starts 6px lower (y68). Right inset 25.
    padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 25, 0),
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
              style: mtText(16, FontWeight.w600, Colors.black, lh: 19.36),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: 'Notifications',
          child: InkResponse(
            onTap: onBell,
            radius: 20,
            child: const FigmaIcon(
              '$kMtAssets/bell.svg',
              width: 24,
              height: 24,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Empty announcement/hero slot from the design (no content in Figma).
class MentorTasksBanner extends StatelessWidget {
  const MentorTasksBanner({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Container(
      height: 158,
      decoration: BoxDecoration(
        color: mtPrimary,
        borderRadius: BorderRadius.circular(12),
        boxShadow: mtCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          '$kMtAssets/banner_bg.png',
          fit: BoxFit.fill,
          width: double.infinity,
          height: 158,
        ),
      ),
    ),
  );
}

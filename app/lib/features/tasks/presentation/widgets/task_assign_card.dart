import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'mentor_tasks_common.dart';

class TaskAssignCard extends StatelessWidget {
  const TaskAssignCard({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: mtSurface,
      borderRadius: BorderRadius.circular(12),
      boxShadow: mtCardShadow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: mtPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const FigmaIcon(
                '$kMtAssets/assignment_add.svg',
                width: 18.3,
                height: 20.2,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '+ Assign New Task to Students',
                    style: mtText(14, FontWeight.w600, mtOnSurface, lh: 17.5),
                  ),
                  Text(
                    'Deploy department rubrics directly to selected cohorts.',
                    style: mtText(
                      13,
                      FontWeight.w400,
                      mtOnSurfaceVariant,
                      lh: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TaskTap(
          color: mtPrimary,
          height: 40,
          shadow: true,
          onTap: onCreate,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FigmaIcon(
                '$kMtAssets/playlist_add.svg',
                width: 14.3,
                height: 10.5,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Create Assignment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mtText(14, FontWeight.w600, Colors.white, lh: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_avatar.dart';
import '../../domain/entities/placement.dart';
import 'student_details_tokens.dart';
import 'student_details_helpers.dart';

const _departments = {
  'CS': 'Computer Science',
  'IS': 'Information Systems',
  'IT': 'Information Technology',
  'AI': 'Artificial Intelligence',
  'DS': 'Data Science',
  'SE': 'Software Engineering',
  'CE': 'Computer Engineering',
};

class StudentDetailsHeader extends StatelessWidget {
  const StudentDetailsHeader({super.key, required this.placement});

  final Placement placement;

  @override
  Widget build(BuildContext context) {
    final s = placement.student;
    final dept = s.department == null
        ? null
        : (_departments[s.department!.toUpperCase()] ?? s.department);
    final subtitle = [
      dept,
      s.level,
    ].whereType<String>().where((e) => e.isNotEmpty).join(' • ');
    return Padding(
      // Figma: header row x24..350 (exact.md §0).
      padding: const EdgeInsetsDirectional.only(start: 24, end: 40),
      child: Row(
        children: [
          // AppAvatar clips to a circle with BoxFit.cover.
          AppAvatar(
            url: s.avatarUrl,
            initials: s.initials,
            size: 56,
            placeholderAsset: '$sdAssets/avatar_placeholder.png',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          s.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: sdText(
                            18,
                            FontWeight.w600,
                            sdOnSurface,
                            height: 24 / 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: _StatusBadge(status: placement.status),
                        ),
                      ),
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        subtitle,
                        style: sdText(
                          13,
                          FontWeight.w400,
                          sdSecondary,
                          height: 18 / 13,
                        ),
                      ),
                    ),
                  if ((s.universityId ?? '').isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: const BoxDecoration(
                        color: sdSurfaceLow,
                        borderRadius: BorderRadius.all(Radius.circular(9999)),
                      ),
                      child: Text(
                        'ID: ${s.universityId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: sdText(
                          11,
                          FontWeight.w500,
                          sdOnSurfaceVariant,
                          height: 14 / 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = placementStatusLabel(status);
    final (Color bg, Color fg) = switch (label) {
      'Completed' => (sdSuccessContainer, sdSuccess),
      'At risk' || 'Ended' => (sdErrorContainer, sdError),
      'Pending' => (sdSurfaceHigh, sdOnSurfaceVariant),
      _ => (sdPrimaryContainer, sdOnPrimaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.all(Radius.circular(9999)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: sdText(11, FontWeight.w600, fg, height: 14 / 11),
      ),
    );
  }
}

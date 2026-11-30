import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/placement.dart';
import 'student_card_actions.dart';
import 'students_tokens.dart';

class _Variant {
  const _Variant({
    required this.avatarBg,
    required this.badgeBg,
    required this.badgeText,
    required this.label,
    required this.attValue,
    required this.bar,
    required this.delivValue,
    this.dot,
  });

  final Color avatarBg;
  final Color badgeBg;
  final Color badgeText;
  final String label;
  final Color? dot; // null → award icon
  final Color attValue;
  final Color bar;
  final Color delivValue;

  static _Variant of(PlacementHealth h) => switch (h) {
    PlacementHealth.onTrack => const _Variant(
      avatarBg: msPrimaryContainer,
      badgeBg: msSuccessContainer,
      badgeText: msOnSuccessContainer,
      label: 'On Track',
      dot: msSuccess,
      attValue: msOnSurface,
      bar: msPrimary,
      delivValue: msOnSurface,
    ),
    PlacementHealth.needsAttention => const _Variant(
      avatarBg: msPrimaryContainer,
      badgeBg: msPrimaryContainer,
      badgeText: msOnSecondaryContainer,
      label: 'Needs Attention',
      dot: msSecondary,
      attValue: msSecondary,
      bar: msSecondary,
      delivValue: msOnSurface,
    ),
    PlacementHealth.atRisk => const _Variant(
      avatarBg: msErrorContainer,
      badgeBg: msErrorContainer,
      badgeText: msOnErrorContainer,
      label: 'At Risk',
      dot: msError,
      attValue: msError,
      bar: msError,
      delivValue: msError,
    ),
    PlacementHealth.exemplary => const _Variant(
      avatarBg: msPrimaryContainerAlt,
      badgeBg: msPrimaryContainerAlt,
      badgeText: msOnPrimaryContainer,
      label: 'Exemplary',
      attValue: msPrimary,
      bar: msPrimary,
      delivValue: msSuccess,
    ),
  };
}

class StudentCard extends ConsumerWidget {
  const StudentCard({super.key, required this.placement, this.pendingNote});

  final Placement placement;
  final String? pendingNote;

  String get _companyLine {
    final p = placement;
    final company = p.companyName.isNotEmpty
        ? p.companyName
        : (p.opportunityTitle ?? '');
    final track = (p.track ?? '').trim();
    if (track.isEmpty) return company;
    final t = track.toLowerCase().endsWith('track') ? track : '$track Track';
    return company.isEmpty ? t : '$company ($t)';
  }

  String get _avatarAsset {
    final g = placement.studentGender.toLowerCase();
    return g.startsWith('f')
        ? '$msAssets/avatar_female.png'
        : '$msAssets/avatar_male.png';
  }

  String get _riskReason =>
      placement.riskReason ??
      (placement.attendanceRate == null
          ? 'Flagged as at risk — review this placement'
          : 'Attendance at ${placement.attendance.round()}% — below the 60% threshold');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = placement;
    final h = p.health;
    final v = _Variant.of(h);
    final done = p.deliverablesDone ?? 0;
    final total = p.deliverablesTotal ?? 0;
    final complete = total > 0 && done >= total;
    final actions = StudentCardActions(placement: p);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(Routes.mentorStudent(p.id)),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: msShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A. header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: v.avatarBg,
                            shape: BoxShape.circle,
                          ),
                          child: AppAvatar(
                            url: p.student.avatarUrl,
                            initials: p.student.initials,
                            size: 48,
                            background: v.avatarBg,
                            placeholderAsset: _avatarAsset,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                p.student.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: msText(
                                  14,
                                  FontWeight.w600,
                                  msOnSurface,
                                  lh: 20,
                                ),
                              ),
                              if (p.student.subtitle.isNotEmpty)
                                Text(
                                  p.student.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: msText(
                                    13,
                                    FontWeight.w400,
                                    msSecondary,
                                    lh: 18,
                                  ),
                                ),
                              if (_companyLine.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const FigmaIcon(
                                      '$msAssets/company.svg',
                                      width: 11.667,
                                      height: 10.5,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        _companyLine,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: msText(
                                          11,
                                          FontWeight.w500,
                                          msOutline,
                                          lh: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  _Badge(variant: v),
                ],
              ),
              // B. warning banner (at risk)
              if (h == PlacementHealth.atRisk) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0x66FFDAD6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const FigmaIcon(
                        '$msAssets/warning.svg',
                        width: 14.667,
                        height: 12.667,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _riskReason,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: msText(
                            11,
                            FontWeight.w500,
                            msOnErrorContainer,
                            lh: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              // C. metrics box
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: msSurfaceLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const FigmaIcon(
                          '$msAssets/calendar.svg',
                          width: 11.25,
                          height: 12.5,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Attendance Rate',
                            style: msText(
                              11,
                              FontWeight.w500,
                              msSecondary,
                              lh: 14,
                            ),
                          ),
                        ),
                        Text(
                          p.attendanceRate == null
                              ? '–'
                              : '${p.attendance.round()}%',
                          style: msText(
                            11,
                            FontWeight.w600,
                            v.attValue,
                            lh: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9999),
                      child: Container(
                        height: 8,
                        color: msSurfaceHigh,
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: p.attendance / 100,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: v.bar,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const FigmaIcon(
                          '$msAssets/check_circle.svg',
                          width: 12.5,
                          height: 12.5,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Weekly Deliverables',
                            style: msText(
                              11,
                              FontWeight.w500,
                              msSecondary,
                              lh: 14,
                            ),
                          ),
                        ),
                        if (complete) ...[
                          const FigmaIcon(
                            '$msAssets/check_circle_green.svg',
                            width: 11.667,
                            height: 11.667,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          total == 0 && p.deliverablesDone == null
                              ? 'No tasks yet'
                              : '$done / $total Completed',
                          style: msText(
                            11,
                            FontWeight.w600,
                            v.delivValue,
                            lh: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // D. actions
              if (h == PlacementHealth.needsAttention)
                Row(
                  children: [
                    if (pendingNote != null) ...[
                      const FigmaIcon(
                        '$msAssets/clock.svg',
                        width: 11.667,
                        height: 11.667,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          pendingNote!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: msText(
                            11,
                            FontWeight.w500,
                            msSecondary,
                            lh: 14,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    const SizedBox(width: 8),
                    actions,
                  ],
                )
              else
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actions,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.variant});

  final _Variant variant;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: variant.badgeBg,
      borderRadius: BorderRadius.circular(9999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (variant.dot != null)
          StatusDot(variant.dot!)
        else
          const FigmaIcon('$msAssets/award.svg', width: 8.667, height: 11.375),
        const SizedBox(width: 4),
        Text(
          variant.label,
          style: msText(11, FontWeight.w500, variant.badgeText, lh: 14),
        ),
      ],
    ),
  );
}

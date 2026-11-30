import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../internships/domain/entities/opportunity.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'home_card_shell.dart';
import 'home_chip.dart';
import 'home_company_logo.dart';
import 'student_home_style.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.index,
  });

  final Opportunity opportunity;
  final int index;

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    final meta = studentHomeInter(12, FontWeight.w400, AppColors.textSecondary);
    final city = o.location?.trim() ?? '';
    final mode = _workModeLabel(o.workMode);
    final type = _employmentLabel(o.employmentType);
    return HomeCardShell(
      label: '${o.title}, ${o.companyName}',
      onTap: () => context.push(Routes.internship(o.id)),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 15,
            top: 21,
            child: HomeCompanyLogo(url: o.companyLogoUrl, index: index),
          ),
          PositionedDirectional(
            start: 74,
            end: 12,
            top: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  o.companyName.isEmpty ? ' ' : o.companyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: studentHomeInter(
                    12,
                    FontWeight.w600,
                    AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  o.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: studentHomeInter(
                    12,
                    FontWeight.w600,
                    AppColors.textPrimary,
                  ),
                ),
                if (city.isNotEmpty || mode != null) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 20,
                    child: Row(
                      children: [
                        if (city.isNotEmpty) ...[
                          const FigmaIcon(
                            '$kStudentHomeAssets/pin.svg',
                            width: 20,
                            height: 20,
                          ),
                          Flexible(
                            child: Text(
                              city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: meta,
                            ),
                          ),
                        ],
                        if (city.isNotEmpty && mode != null)
                          const SizedBox(width: 24),
                        if (mode != null) ...[
                          _WorkModeIcon(mode: mode),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              mode,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: meta,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (type != null) ...[
                  const SizedBox(height: 6),
                  HomeChip(
                    label: type,
                    style: studentHomeInter(
                      10,
                      FontWeight.w400,
                      AppColors.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma uses the 20px tray (Arhive_light) for "Remote" and the 24px tray
/// (Arhive_alt_big_light, card x142 y54) for "Hybrid". The 24px glyph is
/// centred on the 20px meta row, overhanging it by 2px top and bottom.
class _WorkModeIcon extends StatelessWidget {
  const _WorkModeIcon({required this.mode});

  final String mode;

  @override
  Widget build(BuildContext context) {
    if (mode != 'Hybrid') {
      return const FigmaIcon(
        '$kStudentHomeAssets/work_mode.svg',
        width: 20,
        height: 20,
      );
    }
    return const SizedBox(
      width: 24,
      height: 20,
      child: OverflowBox(
        maxHeight: 24,
        child: FigmaIcon(
          '$kStudentHomeAssets/work_mode_alt.svg',
          width: 24,
          height: 24,
        ),
      ),
    );
  }
}

String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');

String? _workModeLabel(String? raw) {
  final v = raw?.trim() ?? '';
  if (v.isEmpty) return null;
  final s = _norm(v);
  if (s.contains('remote')) return 'Remote';
  if (s.contains('hybrid') || s.contains('hybird')) return 'Hybrid';
  if (s.contains('onsite') || s.contains('office') || s.contains('inperson'))
    return 'On-site';
  return _titleCase(v);
}

String? _employmentLabel(String? raw) {
  final v = raw?.trim() ?? '';
  if (v.isEmpty) return null;
  final s = _norm(v);
  if (s.contains('full')) return 'Full time';
  if (s.contains('part')) return 'Part time';
  return _titleCase(v);
}

String _titleCase(String v) {
  final words = v
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .trim()
      .split(RegExp(r'\s+'));
  final out = words
      .map(
        (w) =>
            w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase(),
      )
      .join(' ');
  return out;
}

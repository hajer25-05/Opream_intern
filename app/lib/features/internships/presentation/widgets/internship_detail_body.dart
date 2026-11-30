import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/components/tag_chip.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/opportunity.dart';
import 'internship_hero.dart';

const _assetDir = 'assets/figma/internship_detail';
const _divider = Color(0x545B5454);

class InternshipDetailBody extends StatelessWidget {
  const InternshipDetailBody({
    super.key,
    required this.opp,
    required this.onBack,
  });

  final Opportunity opp;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final chips = [?_humanize(opp.workMode), ?_humanize(opp.employmentType)];
    final duration = opp.duration;
    final bullets = _aboutBullets(opp);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InternshipHero(imageUrl: opp.imageUrl, onBack: onBack),
        if (opp.title.trim().isNotEmpty) ...[
          const SizedBox(height: 13),
          Text(
            opp.title.trim(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              height: 1.21,
              letterSpacing: 0,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
        if (opp.companyName.isNotEmpty) ...[
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: _CompanyRow(name: opp.companyName),
          ),
        ],
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: Wrap(
              spacing: 25,
              runSpacing: 8,
              children: [for (final c in chips) _chip(c)],
            ),
          ),
        ],
        if (duration != null) ...[
          SizedBox(height: chips.isNotEmpty ? 25 : 18),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 22),
            child: Row(
              children: [
                const FigmaIcon(
                  '$_assetDir/calendar.svg',
                  width: 24,
                  height: 24,
                ),
                Flexible(
                  child: Text(
                    duration,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      height: 1.21,
                      letterSpacing: 0,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 15),
        Container(height: 1, color: _divider),
        const SizedBox(height: 14),
        const Text(
          'About the role',
          style: TextStyle(
            height: 1.21,
            letterSpacing: 0,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 9),
        Padding(
          // Text box spans x 29..367 in the 390 frame.
          padding: const EdgeInsetsDirectional.only(start: 13, end: 7),
          child: bullets.isEmpty
              ? const Text(
                  'No description has been provided for this internship yet.',
                  style: TextStyle(
                    height: 1.21,
                    letterSpacing: 0,
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final b in bullets)
                      Text(
                        '• $b',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          height: 1.21,
                          letterSpacing: 0,
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 30),
        Container(height: 1, color: _divider),
      ],
    );
  }
}

class _CompanyRow extends StatelessWidget {
  const _CompanyRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primaryA35,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const FigmaIcon(
          '$_assetDir/company_doc.svg',
          width: 24,
          height: 24,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            height: 1.21,
            letterSpacing: 0,
            fontSize: 14,
            color: AppColors.primary,
          ),
        ),
      ),
    ],
  );
}

/// "hybrid" -> "Hybrid", "FULL_TIME" -> "Full time", "on-site" -> "On site".
String? _humanize(String? raw) {
  final s = raw
      ?.trim()
      .replaceAll(RegExp(r'[_\-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
  if (s == null || s.isEmpty) return null;
  final lower = s.toLowerCase();
  return lower[0].toUpperCase() + lower.substring(1);
}

/// A sentence end followed by a capitalised word/number, but not after
/// common abbreviations ("e.g. React", "approx. 3", "B.Sc. Computer").
final _sentenceBreak = RegExp(
  r'(?<=[.!?])'
  r'(?<!\b(?:[Ee]\.g|[Ii]\.e|[Ee]tc|[Aa]pprox|[Vv]s|Dr|Mr|Mrs|Ms|Prof|St|Sc|Eng|Inc|Ltd|Co|Jr|Sr|[A-Z])\.)'
  r'\s+(?=[A-Z0-9])',
);

/// Builds the "About the role" bullets: departments first, then the
/// description split into lines (or sentences), then requirements.
List<String> _aboutBullets(Opportunity opp) {
  final out = <String>[];
  String sentence(String s) => RegExp(r'[.!?:;]$').hasMatch(s) ? s : '$s.';

  final departments = opp.departments
      .map((d) => d.trim())
      .where((d) => d.isNotEmpty)
      .toList();
  if (departments.isNotEmpty)
    out.add(sentence('Departments: ${departments.join(', ')}'));

  final marker = RegExp(r'^\s*(?:[-*•●▪]|\d+[.)])\s*');
  var lines = opp.description
      .split(RegExp(r'\r?\n'))
      .map((l) => l.replaceFirst(marker, '').trim())
      .where((l) => l.isNotEmpty)
      .toList();
  if (lines.length == 1) {
    lines = lines.first
        .split(_sentenceBreak)
        .where((l) => l.trim().isNotEmpty)
        .toList();
  }
  out.addAll(lines.map((l) => l.trim()));

  final reqs = opp.requirements
      .map((r) => r.trim())
      .where((r) => r.isNotEmpty)
      .toList();
  final standalone = reqs
      .where((r) => r.contains(':') || r.length > 60)
      .toList();
  final short = reqs.where((r) => !standalone.contains(r)).toList();
  out.addAll(standalone.map(sentence));
  if (short.isNotEmpty)
    out.add(sentence('Required skills: ${short.join(', ')}'));
  return out;
}

Widget _chip(String label) => TagChip(
  label: label,
  horizontalPadding: 9,
  alignment: AlignmentDirectional.centerStart,
  style: const TextStyle(
    letterSpacing: 0,
    fontSize: 10,
    height: 1.0,
    color: AppColors.primary,
  ),
);

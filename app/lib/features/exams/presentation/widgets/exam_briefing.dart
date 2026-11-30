import 'package:flutter/material.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'exam_intro_tokens.dart';

const _companyStyle = TextStyle(
  fontSize: 13,
  height: 18 / 13,
  fontWeight: FontWeight.w500,
  color: introOnSurfaceVariant,
);
const _roleStyle = TextStyle(
  fontSize: 13,
  height: 18 / 13,
  color: introTextSecondary,
);

/// Natural single-line width of [text] as an integer flex weight (>= 1).
int _flexFor(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final w = painter.width;
  painter.dispose();
  return (w * 10).ceil().clamp(1, 1 << 30);
}

class ExamBriefing extends StatelessWidget {
  const ExamBriefing({
    super.key,
    required this.stage,
    required this.title,
    required this.company,
    required this.role,
  });

  final String stage;
  final String title;
  final String company;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: introPrimaryContainer,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(
            stage.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              height: 14 / 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.275,
              color: introOnPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            height: 28 / 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.55,
            color: introOnSurface,
          ),
        ),
        if (company.isNotEmpty || role.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const FigmaIcon(
                '$introAssets/company_building.svg',
                width: 13.333,
                height: 12,
              ),
              const SizedBox(width: 6),
              // Flex weights follow each text's natural width: when both fit they
              // render in full; when they don't, both shrink proportionally and
              // ellipsize (no overflow at 320 px with long names).
              if (company.isNotEmpty)
                Flexible(
                  flex: _flexFor(context, company, _companyStyle),
                  child: Text(
                    company,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _companyStyle,
                  ),
                ),
              if (company.isNotEmpty && role.isNotEmpty) ...[
                const SizedBox(width: 6),
                const Text(
                  '•',
                  style: TextStyle(
                    fontSize: 13,
                    height: 18 / 13,
                    color: introOutlineVariant,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (role.isNotEmpty)
                Flexible(
                  flex: _flexFor(context, role, _roleStyle),
                  child: Text(
                    role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _roleStyle,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

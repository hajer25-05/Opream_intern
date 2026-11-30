import 'package:flutter/material.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'exam_intro_tokens.dart';
import '../../domain/entities/exam.dart';

class _SectionInfo {
  _SectionInfo({
    required this.title,
    required this.count,
    required this.minutes,
    required this.description,
  });

  final String title;
  final int count;
  final int minutes;
  final String description;
}

const _sectionStyles = [
  ('$introAssets/section_a_file.svg', introPrimaryContainer),
  ('$introAssets/section_b_calendar.svg', introPrimaryContainer),
  ('$introAssets/section_c_edit.svg', Color(0x3D1D4DA1)),
];

/// Builds the syllabus cards from [Exam.sections] (questions grouped by
/// section, falling back to question type). Descriptions come from an
/// optional `sections[]` array on the exam payload; otherwise they are
/// summarised from the questions themselves.
List<_SectionInfo> _buildSections(Exam exam) {
  final groups = exam.sections;
  final total = exam.questions.length;

  final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  var i = 0;
  return [
    for (final entry in groups.entries)
      () {
        final name = entry.key.trim().isEmpty ? 'General' : entry.key.trim();
        final qs = entry.value;
        final letter = letters[i % letters.length];
        i++;
        final title = name.toLowerCase().startsWith('section')
            ? name
            : 'Section $letter: $name';
        final share = total == 0 ? 0.0 : qs.length / total;
        final minutes = (exam.durationMinutes * share).round().clamp(
          1,
          1 << 20,
        );
        final metaDesc = exam.sectionDescriptions[name.toLowerCase()] ?? '';
        final points = qs.fold<num>(0, (s, q) => s + q.points);
        final types = {
          for (final q in qs) q.typeLabel.toLowerCase(),
        }.join(', ');
        final fallback =
            '${qs.length} ${types.isEmpty ? '' : '$types '}question${qs.length == 1 ? '' : 's'} '
            'worth ${introFmtNum(points)} point${points == 1 ? '' : 's'} in total.';
        return _SectionInfo(
          title: title,
          count: qs.length,
          minutes: minutes,
          description: metaDesc.isNotEmpty ? metaDesc : fallback,
        );
      }(),
  ];
}

class ExamSyllabus extends StatelessWidget {
  const ExamSyllabus({super.key, required this.exam});

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final sections = _buildSections(exam);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Structure & Syllabus Breakdown',
                  style: TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: introOnSurface,
                  ),
                ),
              ),
              Text(
                '${sections.length} Core ${sections.length == 1 ? 'Module' : 'Modules'}',
                style: const TextStyle(
                  fontSize: 11,
                  height: 14 / 11,
                  fontWeight: FontWeight.w500,
                  color: introTextSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (sections.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: introCardShadow,
            ),
            child: const Text(
              'The question breakdown will appear here once the assessment is published.',
              style: TextStyle(
                fontSize: 13,
                height: 18 / 13,
                color: introTextSecondary,
              ),
            ),
          ),
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _SectionCard(
            info: sections[i],
            icon: _sectionStyles[i % 3].$1,
            tile: _sectionStyles[i % 3].$2,
          ),
        ],
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.info,
    required this.icon,
    required this.tile,
  });

  final _SectionInfo info;
  final String icon;
  final Color tile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: introCardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tile,
              borderRadius: BorderRadius.circular(8),
            ),
            child: FigmaIcon(icon, width: 24, height: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          info.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: FontWeight.w600,
                            color: introOnSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: introSurfaceContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '${info.count} Qs',
                          style: const TextStyle(
                            fontSize: 11,
                            height: 14 / 11,
                            fontWeight: FontWeight.w600,
                            color: introTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  info.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 18 / 13,
                    color: introTextSecondary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const FigmaIcon(
                        '$introAssets/bolt.svg',
                        width: 9.333,
                        height: 11.667,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Approx. ${info.minutes} ${info.minutes == 1 ? 'min' : 'mins'}',
                        style: const TextStyle(
                          fontSize: 11,
                          height: 14 / 11,
                          fontWeight: FontWeight.w500,
                          color: introTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

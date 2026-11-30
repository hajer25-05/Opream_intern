import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/components/tag_chip.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/opportunity.dart';
import 'internship_filters.dart';

const _assets = 'assets/figma/internships_list';
const _cardBorder = Color(0x4F1D4DA1); // primary @ 31%
const _dateColor = Color(0x785B5454); // textSecondary @ 47%

/// "FULL_TIME" / "full-time" → "Full time"; on-site variants → "On-site".
String? _pretty(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final n = normKey(raw);
  if (n == 'onsite') return 'On-site';
  final words = raw
      .trim()
      .replaceAll(RegExp(r'[_\-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .toLowerCase();
  return words[0].toUpperCase() + words.substring(1);
}

/// Category glyph derived from title/track keywords (no backend field), per
/// the spec mapping. Matches substrings of the squashed text so "Back-End",
/// "Database" and "Analyst" hit; short keys that would false-hit inside other
/// words ("ui" in "build", "api" in "rapid") need a whole word.
String _categoryIcon(Opportunity o) {
  final text = [
    o.title,
    ...o.tracks.map((t) => t.title),
  ].join(' ').toLowerCase();
  final squashed = normKey(text);
  final words = text
      .split(RegExp(r'[^a-z0-9]+'))
      .where((w) => w.isNotEmpty)
      .toSet();
  bool has(List<String> keys) => keys.any(squashed.contains);
  bool word(List<String> keys) => keys.any(words.contains);
  if (has(['marketing', 'sales'])) return '$_assets/cat_marketing.svg';
  if (word(['ui', 'ux']) || has(['design'])) return '$_assets/cat_edit.svg';
  if (has(['data', 'analy'])) return '$_assets/cat_calendar.svg';
  if (word(['api']) || has(['backend', 'software', 'code']))
    return '$_assets/cat_code.svg';
  return '$_assets/file_dock.svg'; // frontend / web / mobile / default
}

class InternshipCard extends StatelessWidget {
  const InternshipCard({
    super.key,
    required this.opportunity,
    required this.bookmarked,
    required this.onTap,
    required this.onBookmark,
  });

  final Opportunity opportunity;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    final mode = _pretty(o.workMode);
    final type = _pretty(o.employmentType);
    final date = Fmt.date(o.deadline ?? o.displayDate);

    return SizedBox(
      height: 100,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              PositionedDirectional(
                start: 15,
                top: 16,
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryA35,
                    shape: BoxShape.circle,
                  ),
                  child: FigmaIcon(_categoryIcon(o), width: 24, height: 24),
                ),
              ),
              PositionedDirectional(
                start: 75,
                top: 15,
                end: 50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (mode != null || type != null)
                PositionedDirectional(
                  start: 75,
                  top: 61,
                  end: 13,
                  // the date sits below the tags (top ~76.5), never beside them
                  child: Row(
                    children: [
                      if (mode != null) Flexible(child: _tag(mode)),
                      if (mode != null && type != null)
                        const SizedBox(width: 14),
                      if (type != null) Flexible(child: _tag(type)),
                    ],
                  ),
                ),
              PositionedDirectional(
                end: 5,
                top: 11,
                child: Semantics(
                  button: true,
                  label: bookmarked ? 'Remove bookmark' : 'Bookmark',
                  child: InkResponse(
                    onTap: onBookmark,
                    radius: 20,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Center(
                        child: bookmarked
                            ? SvgPicture.string(
                                _bookmarkFilledSvg,
                                width: 24,
                                height: 24,
                              )
                            : const FigmaIcon(
                                '$_assets/bookmark.svg',
                                width: 24,
                                height: 24,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              if (date.isNotEmpty)
                PositionedDirectional(
                  end: 11,
                  bottom: 9,
                  child: Text(
                    date,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: _dateColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The design's Bookmark_light glyph, filled in brand blue for the saved
/// state (not designed).
const _bookmarkFilledSvg =
    '<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M14.4713 17.656L15.1465 18.1866C17.2565 19.8444 18.3114 20.6733 19.1557 20.2629C20 19.8525 20 18.5109 '
    '20 15.8276V9C20 6.17157 20 4.75736 19.1213 3.87868C18.2426 3 16.8284 3 14 3H10C7.17157 3 5.75736 3 4.87868 '
    '3.87868C4 4.75736 4 6.17157 4 9V15.8276C4 18.5109 4 19.8525 4.84429 20.2629C5.68859 20.6733 6.74355 19.8444 '
    '8.85346 18.1866L9.52871 17.656C10.7151 16.7239 11.3083 16.2578 12 16.2578C12.6917 16.2578 13.2849 16.7239 '
    '14.4713 17.656Z" fill="#1D4DA1" stroke="#1D4DA1"/></svg>';

Widget _tag(String label) => TagChip(
  label: label,
  horizontalPadding: 9,
  alignment: AlignmentDirectional.centerStart,
  overflow: TextOverflow.ellipsis,
  style: const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.primary,
    height: 1.2,
  ),
);

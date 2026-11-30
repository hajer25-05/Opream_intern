import 'package:flutter/material.dart';

import 'mentor_home_style.dart';
import 'mentor_line_box.dart';

/// Section title + "See all" link. The gaps above/below the title row belong
/// to this widget so the link's tap target can extend into them (47-53 px
/// tall, 64 px wide) without moving anything visually.
class MentorSectionHeader extends StatelessWidget {
  const MentorSectionHeader({
    super.key,
    required this.title,
    required this.start,
    required this.end,
    required this.gapAbove,
    required this.gapBelow,
    required this.onSeeAll,
  });

  final String title;
  final double start;
  final double end;
  final double gapAbove;
  final double gapBelow;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: start,
            end: end,
            top: gapAbove,
            bottom: gapBelow,
          ),
          // Figma boxes: title 24 high, "See all" 15 high starting 5 lower.
          child: MentorLineBox(
            fontSize: 20,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kMhSectionTitle,
                  ),
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 12, top: 5),
                  child: Text('See all', style: kMhLink),
                ),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: end > 14 ? end - 14 : 0,
          width: 64,
          child: Semantics(
            button: true,
            label: 'See all ${title.toLowerCase()}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
            ),
          ),
        ),
      ],
    );
  }
}

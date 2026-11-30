import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'mentor_activity.dart';
import 'mentor_home_style.dart';

/// 358 wide, no fill, 1 px inside stroke, radius 20. Rows are 50 (two-line) or
/// 52 px tall, split by a 1 px `#1D4DA1`@39% divider.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.items, required this.now});

  final List<MentorActivity> items;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: kMhCardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: kMhDivider),
            _ActivityRow(item: items[i], now: now),
          ],
        ],
      ),
    );
  }
}

const kMhBadgeText = TextStyle(
  fontSize: 12,
  height: 1.21,
  fontWeight: FontWeight.w600,
);

/// One activity row: 30 px circle at start 19, text at start 74 (never runs
/// under the badge), badge 8 px from the end edge.
///
/// Figma draws two row geometries (rel row top), and the build picks one by
/// the title's rendered line count:
/// * two-line title (row 1): title top 2, timestamp right under it (top 32),
///   circle top 10, badge bottom level with the timestamp bottom, height 50.
/// * one-line title (row 2): title top 5, timestamp 6 below it (top 26),
///   circle top 8, badge bottom 4 below the timestamp bottom, height 52.
class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item, required this.now});

  final MentorActivity item;
  final DateTime now;

  static const double _start = 19;
  static const double _end = 8;
  static const double _textStart = 74; // 19 + 30 circle + 25

  bool _wraps(BuildContext context, double rowWidth) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    final direction = Directionality.of(context);
    var badgeWidth = 0.0;
    final badge = item.badge;
    if (badge != null) {
      final label = TextPainter(
        text: TextSpan(text: badge.label, style: base.merge(kMhBadgeText)),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      badgeWidth = label.width + 10;
      label.dispose();
    }
    final textWidth = rowWidth - _textStart - _end - badgeWidth;
    if (textWidth <= 0) return true;
    final title = TextPainter(
      text: TextSpan(text: item.title, style: base.merge(kMhActivityTitle)),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: textWidth);
    final lines = title.computeLineMetrics().length;
    title.dispose();
    return lines > 1;
  }

  @override
  Widget build(BuildContext context) {
    final completed = item.kind == ActivityKind.completed;
    return InkWell(
      onTap: () => context.push(item.route),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoLines = _wraps(context, constraints.maxWidth);
          final top = twoLines ? 2.0 : 5.0;
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: twoLines ? 50 : 52),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: _start,
                end: _end,
                top: top,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: (twoLines ? 10 : 8) - top),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: completed ? kMhSuccessFill : kMhInfoCircle,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: FigmaIcon(
                        completed ? kMhCompletedIcon : kMhReportIcon,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 25),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: kMhActivityTitle,
                              ),
                              SizedBox(height: twoLines ? 0 : 6),
                              Text(
                                item.timeLabel(now),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: kMhSmall,
                              ),
                              // The badge bottom-aligns with this column.
                              if (!twoLines) const SizedBox(height: 4),
                            ],
                          ),
                        ),
                        if (item.badge != null) _StatusPill(badge: item.badge!),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 18 px pill (radius 9), 5 px side padding, 12/600 text centred.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.badge});

  final ActivityBadge badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: badge.fill,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        badge.label,
        textAlign: TextAlign.center,
        style: kMhBadgeText.copyWith(color: badge.text),
      ),
    );
  }
}

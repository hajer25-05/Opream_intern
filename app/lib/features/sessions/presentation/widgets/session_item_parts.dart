import 'package:flutter/material.dart';

import 'session_tokens.dart';

/// `#F3F4F5` inset box: padding 12, gap 4; header gap 6 + overline (600 11, ls 0.55).
class SessionInfoBox extends StatelessWidget {
  const SessionInfoBox({
    super.key,
    required this.icon,
    required this.label,
    required this.text,
  });

  final Widget icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: msGrey3,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              icon,
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: msT(
                    11,
                    FontWeight.w600,
                    msMuted,
                    lh: 14,
                    spacing: 0.55,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: msT(13, FontWeight.w400, msInk, lh: 18),
          ),
        ],
      ),
    );
  }
}

/// Item card: radius 12, padding 16, `#000` 5% (0,1) blur 2.
class SessionItemCard extends StatelessWidget {
  const SessionItemCard({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: msShadow5,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    );
  }
}

/// Item header: [leading] (44 px) centred against a text column that starts
/// with an 18 px pill slot, then title (lh 22) and subtitle (lh 18); the
/// day/time column is top-aligned on the end side.
class SessionItemHeader extends StatelessWidget {
  const SessionItemHeader({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.subtitleLines,
    required this.dayLabel,
    required this.dayColor,
    required this.time,
    this.pill,
  });

  final Widget leading;
  final Widget? pill;
  final String title;
  final String subtitle;
  final int subtitleLines;
  final String dayLabel;
  final Color dayColor;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 18,
                      child: pill == null
                          ? null
                          : Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: pill,
                              ),
                            ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: msT(16, FontWeight.w600, msInk, lh: 22),
                    ),
                    Text(
                      subtitle,
                      maxLines: subtitleLines,
                      overflow: TextOverflow.ellipsis,
                      style: msT(13, FontWeight.w400, msMuted, lh: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              dayLabel,
              maxLines: 1,
              style: msT(14, FontWeight.w600, dayColor, lh: 20),
            ),
            Text(
              time,
              maxLines: 1,
              style: msT(13, FontWeight.w400, msMuted, lh: 18),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Page header with an optional back arrow, a title and optional [trailing]
/// widget. Defaults: 40 px tall, 40x40 back hit area, 16/600 black title.
///
/// Without [onBack] the title starts at [startInset] (16) like the Figma tab
/// pages; with it the arrow sits at x8 with a 40 px target so the 24 px glyph
/// stays at x16 and the title at x48.
class BackHeader extends StatelessWidget {
  const BackHeader({
    super.key,
    required this.title,
    this.onBack,
    this.backIcon = const Icon(
      Icons.arrow_back,
      size: 24,
      color: AppColors.textPrimary,
    ),
    this.trailing,
    this.height = 40,
    this.hitSize = 40,
    this.startInset = 16,
    this.backStartInset = 8,
    this.gap = 0,
    this.titleStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    this.endInset = 0,
  });

  final String title;
  final VoidCallback? onBack;

  /// Back glyph (e.g. a `FigmaIcon`).
  final Widget backIcon;
  final Widget? trailing;
  final double height;
  final double hitSize;
  final double startInset;
  final double backStartInset;

  /// Space between the back button and the title.
  final double gap;
  final TextStyle titleStyle;
  final double endInset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          SizedBox(width: onBack != null ? backStartInset : startInset),
          if (onBack != null) ...[
            Semantics(
              button: true,
              label: 'Back',
              child: InkResponse(
                onTap: onBack,
                radius: hitSize / 2,
                child: SizedBox(
                  width: hitSize,
                  height: hitSize,
                  child: Center(child: backIcon),
                ),
              ),
            ),
            if (gap > 0) SizedBox(width: gap),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle,
            ),
          ),
          ?trailing,
          SizedBox(width: endInset),
        ],
      ),
    );
  }
}

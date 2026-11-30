import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Section title with a trailing "See all" action (student home, mentor
/// home). Defaults: 20/600 title, 12/600 primary action, `start 20 / end 24`.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onAction,
    this.actionLabel = 'See all',
    this.padding = const EdgeInsetsDirectional.only(start: 20, end: 24),
    this.titleStyle = const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.textDark,
    ),
    this.actionStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.primary,
    ),
    this.actionGap = 12,
    this.actionTopPadding = 0,
    this.titleMaxLines,
    this.actionSemanticLabel,
  });

  final String title;

  /// Null hides the action.
  final VoidCallback? onAction;
  final String actionLabel;
  final EdgeInsetsGeometry padding;
  final TextStyle titleStyle;
  final TextStyle actionStyle;

  /// Space between title and action.
  final double actionGap;

  /// Extra top inset of the action text (Figma baseline offset).
  final double actionTopPadding;
  final int? titleMaxLines;
  final String? actionSemanticLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: actionTopPadding > 0
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: titleMaxLines,
              overflow: titleMaxLines == null ? null : TextOverflow.ellipsis,
              style: titleStyle,
            ),
          ),
          if (onAction != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Semantics(
                button: true,
                label: actionSemanticLabel,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: actionGap,
                    top: actionTopPadding,
                  ),
                  child: Text(actionLabel, style: actionStyle),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

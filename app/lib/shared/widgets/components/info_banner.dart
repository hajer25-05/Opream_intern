import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Info / error / hint banner: a tinted rounded box with an optional icon +
/// title row and a body message. Tappable when [onTap] is set.
///
/// Defaults give a neutral hint strip (min height 43, centred 16px grey text).
/// For the red "link expired" banner pass [icon], [title], an error
/// [backgroundColor], radius 20 and [titleStyle].
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.onTap,
    this.backgroundColor = const Color(0x421D4DA1),
    this.radius = 0,
    this.minHeight = 43,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 11.5),
    this.margin,
    this.messageStyle = const TextStyle(
      fontSize: 16,
      height: 1.21,
      letterSpacing: 0,
      color: AppColors.textSecondary,
    ),
    this.titleStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.danger,
    ),
    this.textAlign = TextAlign.center,
    this.iconGap = 6,
    this.titleGap = 8,
    this.borderColor,
  });

  final String message;
  final String? title;

  /// Leading icon next to [title] (e.g. a `FigmaIcon`).
  final Widget? icon;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final double radius;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final TextStyle messageStyle;
  final TextStyle titleStyle;
  final TextAlign textAlign;
  final double iconGap;

  /// Space between the title row and the message.
  final double titleGap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final hasHead = title != null || icon != null;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasHead) ...[
          Row(
            children: [
              if (icon != null) ...[icon!, SizedBox(width: iconGap)],
              if (title != null)
                Flexible(child: Text(title!, style: titleStyle)),
            ],
          ),
          SizedBox(height: titleGap),
        ],
        Text(message, textAlign: textAlign, style: messageStyle),
      ],
    );
    final banner = Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: minHeight),
          alignment: hasHead ? null : Alignment.center,
          padding: padding,
          child: body,
        ),
      ),
    );
    return margin == null ? banner : Padding(padding: margin!, child: banner);
  }
}

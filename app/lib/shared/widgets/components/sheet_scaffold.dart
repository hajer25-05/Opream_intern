import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Content scaffold for modal bottom sheets: safe area, padding, optional
/// title, then [children] in a min-size column. Pair with [showAppSheet].
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.children,
    this.title,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
    this.titleStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textDark,
    ),
    this.titleGap = 6,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final List<Widget> children;
  final String? title;
  final EdgeInsetsGeometry padding;
  final TextStyle titleStyle;
  final double titleGap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            if (title != null) ...[
              Text(title!, style: titleStyle),
              SizedBox(height: titleGap),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// `showModalBottomSheet` with the app defaults: white, drag handle, top
/// radius [radius] (null keeps Material's default shape).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  double? radius = 20,
  Color backgroundColor = Colors.white,
  bool showDragHandle = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    showDragHandle: showDragHandle,
    backgroundColor: backgroundColor,
    shape: radius == null
        ? null
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
          ),
    builder: builder,
  );
}

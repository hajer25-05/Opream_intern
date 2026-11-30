import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../figma_icon.dart';

/// How the 1px bottom rule is painted.
enum UnderlineStyle {
  /// CSS `border-bottom` on a radius-10 box: the line tapers up the corners
  /// (login screen). Thickens to 1.5 px on focus/error.
  tapered,

  /// A plain stroked quad-curve rule that curves up into the corners
  /// (activate / forgot-password screens). Always 1 px.
  stroked,
}

/// Auth-style underline text field: leading Figma icon, borderless input and
/// a rounded bottom rule that is grey, primary on focus, red on error.
///
/// Pass your own [focusNode]; the field repaints when its focus changes.
class UnderlineTextField extends StatefulWidget {
  const UnderlineTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.iconAsset,
    this.label,
    this.hintText,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.enabled = true,
    this.obscureText = false,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.padding = const EdgeInsetsDirectional.fromSTEB(13, 13, 13, 14),
    this.iconSize = 24,
    this.iconGap = 10,
    this.fontSize = 16,
    this.textColor = AppColors.textDark,
    this.hintColor = AppColors.textSecondary,
    this.lineHeight = 1.21,
    this.cursorHeight,
    this.restColor = AppColors.textSecondary,
    this.focusColor = AppColors.primary,
    this.errorColor = AppColors.danger,
    this.underlineStyle = UnderlineStyle.tapered,
    this.trailing,
    this.errorTextStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.danger,
      height: 1.21,
    ),
    this.errorPadding = const EdgeInsetsDirectional.only(start: 13, top: 4),
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String iconAsset;

  /// Accessible name (the visible label is usually a separate Text above).
  final String? label;
  final String? hintText;

  /// Error message shown under the field; non-null also colours the rule red.
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final bool enabled;
  final bool obscureText;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry padding;
  final double iconSize;
  final double iconGap;
  final double fontSize;
  final Color textColor;
  final Color hintColor;
  final double lineHeight;
  final double? cursorHeight;
  final Color restColor;
  final Color focusColor;
  final Color errorColor;
  final UnderlineStyle underlineStyle;

  /// Widget after the input (e.g. a show/hide password toggle).
  final Widget? trailing;
  final TextStyle errorTextStyle;
  final EdgeInsetsGeometry errorPadding;

  @override
  State<UnderlineTextField> createState() => _UnderlineTextFieldState();
}

class _UnderlineTextFieldState extends State<UnderlineTextField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(UnderlineTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    final hasError = widget.error != null;
    final color = hasError
        ? widget.errorColor
        : (focused ? widget.focusColor : widget.restColor);
    final thickness =
        widget.underlineStyle == UnderlineStyle.tapered && (focused || hasError)
        ? 1.5
        : 1.0;
    final decoration = InputDecoration(
      hintText: widget.hintText,
      hintStyle: TextStyle(
        fontSize: widget.fontSize,
        height: widget.lineHeight,
        color: widget.hintColor,
      ),
      counterText: '',
      filled: false,
      isCollapsed: true,
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.focusNode.requestFocus,
          child: CustomPaint(
            painter: _UnderlinePainter(
              color: color,
              width: thickness,
              style: widget.underlineStyle,
            ),
            child: Padding(
              padding: widget.padding,
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: FigmaIcon(
                      widget.iconAsset,
                      width: widget.iconSize,
                      height: widget.iconSize,
                    ),
                  ),
                  SizedBox(width: widget.iconGap),
                  Expanded(
                    child: Semantics(
                      label: widget.label,
                      child: TextField(
                        controller: widget.controller,
                        focusNode: widget.focusNode,
                        readOnly: widget.readOnly,
                        enabled: widget.enabled,
                        obscureText: widget.obscureText,
                        enableSuggestions: !widget.obscureText,
                        autocorrect: false,
                        maxLength: widget.maxLength,
                        keyboardType: widget.keyboardType,
                        textInputAction: widget.textInputAction,
                        autofillHints: widget.autofillHints,
                        inputFormatters: widget.inputFormatters,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        cursorColor: widget.focusColor,
                        cursorHeight: widget.cursorHeight,
                        style: TextStyle(
                          fontSize: widget.fontSize,
                          color: widget.textColor,
                          height: widget.lineHeight,
                        ),
                        decoration: decoration,
                      ),
                    ),
                  ),
                  if (widget.trailing != null) widget.trailing!,
                ],
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: widget.errorPadding,
            child: Text(widget.error!, style: widget.errorTextStyle),
          ),
      ],
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.color,
    required this.width,
    required this.style,
  });

  final Color color;
  final double width;
  final UnderlineStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 10.0;
    if (style == UnderlineStyle.tapered) {
      final outer = RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(r),
      );
      final inner = RRect.fromRectAndCorners(
        Rect.fromLTRB(0, 0, size.width, size.height - width),
        topLeft: const Radius.circular(r),
        topRight: const Radius.circular(r),
        bottomLeft: Radius.elliptical(r, r - width),
        bottomRight: Radius.elliptical(r, r - width),
      );
      canvas.drawDRRect(outer, inner, Paint()..color = color);
    } else {
      final y = size.height - 0.5;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      final path = Path()
        ..moveTo(0.5, y - r * 0.6)
        ..quadraticBezierTo(0.5, y, r, y)
        ..lineTo(size.width - r, y)
        ..quadraticBezierTo(size.width - 0.5, y, size.width - 0.5, y - r * 0.6);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color || old.width != width || old.style != style;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icon.dart';

const _kAssets = 'assets/figma/forgot_password';

class ForgotEmailField extends StatelessWidget {
  const ForgotEmailField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final line = hasError
        ? AppColors.danger
        : focusNode.hasFocus
        ? AppColors.primary
        : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CustomPaint(
        foregroundPainter: _UnderlinePainter(line),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: focusNode.requestFocus,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                const FigmaIcon('$_kAssets/user.svg', width: 24, height: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    cursorColor: AppColors.primary,
                    style: const TextStyle(
                      height: 1.21,
                      letterSpacing: 0,
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                    ),
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The Figma field has a 1px bottom border clipped by a 10px corner radius,
/// which renders as an underline whose ends curve upwards and fade out.
class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter(this.color);
  final Color color;

  static const _r = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 0.5;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(Offset(_r, y), Offset(size.width - _r, y), paint);
    final left = Rect.fromCircle(
      center: Offset(_r, size.height - _r),
      radius: _r - 0.5,
    );
    final right = Rect.fromCircle(
      center: Offset(size.width - _r, size.height - _r),
      radius: _r - 0.5,
    );
    const steps = [0.8, 0.55, 0.35, 0.18];
    const sweep = 0.3; // radians per step (~70 degrees in total)
    for (var i = 0; i < steps.length; i++) {
      final p = Paint()
        ..color = color.withValues(alpha: color.a * steps[i])
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawArc(left, math.pi / 2 + i * sweep, sweep, false, p);
      canvas.drawArc(right, math.pi / 2 - (i + 1) * sweep, sweep, false, p);
    }
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) => old.color != color;
}

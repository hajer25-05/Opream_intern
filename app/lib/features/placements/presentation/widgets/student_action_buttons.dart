import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'student_details_tokens.dart';

class StudentActionButtons extends StatelessWidget {
  const StudentActionButtons({
    super.key,
    required this.submitting,
    required this.onSession,
    required this.onEvaluate,
  });

  final bool submitting;
  final VoidCallback onSession;
  final VoidCallback onEvaluate;

  static const _sessionLabel = '1:1 Session';
  static const _submitLabel = 'Submit Evaluation';
  static const _hPad = 12.0;
  static const _between = 20.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final style = sdText(14, FontWeight.w600, sdPrimary, height: 20 / 14);
        final needed =
            (_hPad * 2 + 14 + 6 + sdTextWidth(context, _sessionLabel, style)) +
            _between +
            (_hPad * 2 + 15 + 6 + sdTextWidth(context, _submitLabel, style));
        final compact = needed > constraints.maxWidth;
        final session = _Button(
          color: sdSurfaceHigh,
          onTap: onSession,
          compact: compact,
          icon: const FigmaIcon('$sdAssets/calendar.svg'),
          label: _sessionLabel,
          labelColor: sdPrimary,
        );
        final submit = _Button(
          color: sdPrimary,
          shadow: true,
          compact: compact,
          onTap: submitting ? null : onEvaluate,
          icon: submitting
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const FigmaIcon(
                  '$sdAssets/submit_evaluation.svg',
                  width: 15,
                  height: 15,
                ),
          label: _submitLabel,
          labelColor: Colors.white,
        );
        if (compact) {
          return Row(
            children: [
              Expanded(child: session),
              const SizedBox(width: 12),
              Expanded(child: submit),
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            session,
            const SizedBox(width: _between),
            submit,
          ],
        );
      },
    ),
  );
}

class _Button extends StatelessWidget {
  const _Button({
    required this.color,
    required this.onTap,
    required this.icon,
    required this.label,
    required this.labelColor,
    this.shadow = false,
    this.compact = false,
  });

  final Color color;
  final VoidCallback? onTap;
  final Widget icon;
  final String label;
  final Color labelColor;
  final bool shadow;

  /// Narrow screens: the button fills its slot and the label scales down.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      softWrap: false,
      style: sdText(14, FontWeight.w600, labelColor, height: 20 / 14),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        boxShadow: shadow
            ? const [
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 4),
                  blurRadius: 6,
                  spreadRadius: -1,
                ),
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Material(
        color: color,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          onTap: onTap,
          child: Container(
            height: 48,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : StudentActionButtons._hPad,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 6),
                if (compact)
                  Flexible(
                    child: FittedBox(fit: BoxFit.scaleDown, child: text),
                  )
                else
                  text,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

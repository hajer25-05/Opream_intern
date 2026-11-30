import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_question_content.dart';
import 'exam_take_style.dart';

// ---------------------------------------------------------------------------
// Option tiles (exam_question.exact §4)
// ---------------------------------------------------------------------------

/// Round (single choice) or rounded-square (multi) indicator.
class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.size,
    required this.color,
    required this.multi,
    this.child,
    this.shadow = false,
  });

  final double size;
  final Color color;
  final bool multi;
  final Widget? child;
  final bool shadow;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      shape: multi ? BoxShape.rectangle : BoxShape.circle,
      borderRadius: multi ? BorderRadius.circular(size / 4) : null,
      boxShadow: shadow ? examShadowSm : null,
    ),
    child: child,
  );
}

class ExamOptionTile extends StatelessWidget {
  const ExamOptionTile({
    super.key,
    required this.look,
    required this.letter,
    required this.text,
    required this.selected,
    required this.multi,
    required this.enabled,
    required this.onTap,
  });

  final QuestionLook look;
  final String letter;
  final String text;
  final bool selected;
  final bool multi;
  final bool enabled;
  final VoidCallback onTap;

  /// V8 inline code inside option labels (#E1E3E4, LMono 600 12/16).
  Widget _lightChip(String c) => inlineCodeChip(
    c,
    examMono(12, ExamTokens.text, height: 16, weight: FontWeight.w600),
    bg: ExamTokens.surfaceHigh,
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
  );

  Widget _tile({
    required Color color,
    required EdgeInsets padding,
    required Widget child,
    List<BoxShadow>? shadow,
  }) {
    final radius = BorderRadius.circular(12);
    final tile = DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
      child: Material(
        // Tiles sit on white; flatten alpha tints so the drop shadow doesn't
        // show through them (Figma hides shadows behind fills).
        color: Color.alphaBlend(color, Colors.white),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: enabled ? onTap : null,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: 'Option $letter',
      child: Opacity(opacity: enabled ? 1 : 0.5, child: tile),
    );
  }

  @override
  Widget build(BuildContext context) => switch (look) {
    QuestionLook.canonical => _canonical(),
    QuestionLook.terminal => _card(),
    QuestionLook.diagram => _radio(),
    QuestionLook.selectors => _subtitle(),
    QuestionLook.submit => _code(),
  };

  /// 70:1891 — grey tile, 28 r8 letter box, trailing 20 radio; selected =
  /// solid primary.
  Widget _canonical() {
    final fg = selected ? ExamTokens.onPrimary : ExamTokens.text;
    final code = wholeCodeSpan(text);
    final Widget label = code != null
        ? Text(
            code,
            style: examMono(14, fg, height: 20, weight: FontWeight.w600),
          )
        : richInlineCode(
            text,
            examInter(
              14,
              selected ? FontWeight.w500 : FontWeight.w400,
              fg,
              height: 20,
            ),
            (c) => inlineCodeChip(
              c,
              examMono(11, fg, height: 14),
              bg: selected ? const Color(0x26F8F7FF) : ExamTokens.surfaceHigh,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            ),
          );
    return _tile(
      color: selected ? ExamTokens.primary : ExamTokens.surfaceLow,
      shadow: selected ? examShadowXs : null,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0x33F8F7FF)
                          : ExamTokens.surfaceMid,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      letter,
                      style: examInter(12, FontWeight.w600, fg, height: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: label),
                ],
              ),
            ),
          ),
          _Indicator(
            size: 20,
            multi: multi,
            color: selected ? ExamTokens.onPrimary : ExamTokens.surfaceHigh,
            child: selected
                ? const FigmaIcon(
                    '$examQuestionAsset/option_check_selected.svg',
                    width: 11.93,
                    height: 9.1,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  /// V2 (72:5712) — white card, 28 letter circle, "Your Selection" tag.
  Widget _card() {
    final code = wholeCodeSpan(text);
    final style = examInter(
      14,
      selected ? FontWeight.w500 : FontWeight.w400,
      ExamTokens.text,
      height: 21,
    );
    final Widget label = code != null
        ? Text(
            code,
            style: examMono(
              14,
              ExamTokens.text,
              height: 21,
              weight: FontWeight.w600,
            ),
          )
        : richInlineCode(text, style, _lightChip);
    return _tile(
      color: selected ? const Color(0x66DAE2FD) : Colors.white,
      shadow: examShadowSm,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ExamTokens.surfaceMid,
              shape: multi ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: multi ? BorderRadius.circular(8) : null,
              boxShadow: selected ? examShadowSm : null,
            ),
            child: Text(
              letter,
              style: examInter(
                14,
                FontWeight.w600,
                ExamTokens.textSecondary,
                height: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selected)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ExamTokens.tint,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          'Your Selection',
                          style: examInter(
                            11,
                            FontWeight.w600,
                            ExamTokens.primaryBright,
                            height: 14,
                          ),
                        ),
                      ),
                    ),
                  label,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// V1 (71:3218) — grey tile, leading 20 radio + small letter, caption.
  Widget _radio() {
    final code = wholeCodeSpan(text);
    final style = selected
        ? examInter(
            14,
            FontWeight.w600,
            ExamTokens.onPrimaryContainer,
            height: 20,
          )
        : examInter(14, FontWeight.w400, ExamTokens.text, height: 20);
    final Widget label = code != null
        ? Text(
            code,
            style: examMono(
              14,
              style.color!,
              height: 20,
              weight: FontWeight.w600,
            ),
          )
        : richInlineCode(text, style, _lightChip);
    final letterText = Text(
      letter,
      style: examInter(
        11,
        FontWeight.w700,
        selected ? ExamTokens.primaryBright : ExamTokens.textMuted,
        height: 14,
      ),
    );
    return _tile(
      color: selected ? const Color(0x66DAE1FF) : ExamTokens.surfaceLow,
      shadow: selected ? examShadowSm : null,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: _Indicator(
              size: 20,
              multi: multi,
              shadow: selected,
              color: selected
                  ? ExamTokens.primaryBright
                  : ExamTokens.surfaceHigh,
              child: selected
                  ? const FigmaIcon(
                      '$examQuestionAsset/check_9x7.svg',
                      width: 9.51,
                      height: 7.01,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: selected
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      letterText,
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label,
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  const FigmaIcon(
                                    '$examQuestionAsset/verified_badge.svg',
                                    width: 12.83,
                                    height: 12.25,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Selected for submission',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: examInter(
                                        11,
                                        FontWeight.w500,
                                        ExamTokens.primaryBright,
                                        height: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      letterText,
                      const SizedBox(width: 6),
                      Expanded(child: label),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// V6 (72:5266) — white card, 32 letter circle, title + subtitle, trailing
  /// 24 check.
  Widget _subtitle() {
    final (title, subtitle) = splitOptionText(text);
    final code = wholeCodeSpan(title);
    final titleStyle = examInter(
      14,
      FontWeight.w600,
      selected ? const Color(0xFF131B2E) : ExamTokens.text,
      height: 20,
    );
    return _tile(
      color: selected ? ExamTokens.tint : Colors.white,
      shadow: examShadowSm,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Row(
                children: [
                  _Indicator(
                    size: 32,
                    multi: multi,
                    color: selected
                        ? ExamTokens.primaryBright
                        : ExamTokens.surfaceMid,
                    child: Text(
                      letter,
                      style: examInter(
                        14,
                        FontWeight.w600,
                        selected ? Colors.white : ExamTokens.text,
                        height: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        code != null
                            ? Text(
                                code,
                                style: examMono(
                                  14,
                                  titleStyle.color!,
                                  height: 20,
                                  weight: FontWeight.w600,
                                ),
                              )
                            : richInlineCode(title, titleStyle, _lightChip),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              subtitle,
                              style: selected
                                  ? examInter(
                                      11,
                                      FontWeight.w600,
                                      const Color(0xFF5C647A),
                                      height: 14,
                                    )
                                  : examInter(
                                      11,
                                      FontWeight.w500,
                                      ExamTokens.textSecondary,
                                      height: 14,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Indicator(
            size: 24,
            multi: multi,
            color: selected ? ExamTokens.primaryBright : ExamTokens.surfaceMid,
            child: selected
                ? const FigmaIcon(
                    '$examQuestionAsset/check_11x8.svg',
                    width: 10.87,
                    height: 8.02,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  /// V10 (70:2598 §4.4) — "Option A (Selected)" label + code body.
  Widget _code() {
    final code = wholeCodeSpan(text);
    final bodyColor = selected ? ExamTokens.text : ExamTokens.textSecondary;
    final Widget body = code != null
        ? Text(code, style: examMono(13, bodyColor, height: 18))
        : richInlineCode(
            text,
            examInter(
              14,
              selected ? FontWeight.w500 : FontWeight.w400,
              bodyColor,
              height: 20,
            ),
            _lightChip,
          );
    return _tile(
      color: selected ? const Color(0x4DDAE2FD) : ExamTokens.surfaceLow,
      shadow: selected ? examShadowSm : null,
      padding: EdgeInsets.all(selected ? 14 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: _Indicator(
              size: 20,
              multi: multi,
              color: selected ? ExamTokens.primary : ExamTokens.surfaceHigh,
              child: selected
                  ? const FigmaIcon(
                      '$examSubmitAsset/check_selected.svg',
                      width: 9.51,
                      height: 7.01,
                    )
                  : Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: ExamTokens.outline,
                        shape: BoxShape.circle,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selected
                            ? 'Option $letter (Selected)'
                            : 'Option $letter',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: selected
                            ? examInter(
                                12,
                                FontWeight.w700,
                                ExamTokens.primary,
                                height: 16,
                              )
                            : examInter(
                                12,
                                FontWeight.w500,
                                ExamTokens.textSecondary,
                                height: 16,
                              ),
                      ),
                    ),
                    if (selected)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: ExamTokens.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                selected
                    ? Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xCCFFFFFF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: body,
                      )
                    : Padding(padding: const EdgeInsets.all(6), child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

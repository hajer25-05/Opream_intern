import 'package:flutter/material.dart';

import '../../../domain/entities/exam.dart';
import 'exam_answer_field.dart';
import 'exam_compact_code.dart';
import 'exam_diagram_card.dart';
import 'exam_flag_button.dart';
import 'exam_hint_card.dart';
import 'exam_inline_snippet.dart';
import 'exam_option_tile.dart';
import 'exam_question_content.dart';
import 'exam_selectors_card.dart';
import 'exam_take_style.dart';
import 'exam_terminal_code.dart';

// ---------------------------------------------------------------------------
// Question view
// ---------------------------------------------------------------------------

class ExamQuestionView extends StatelessWidget {
  const ExamQuestionView({
    super.key,
    required this.question,
    required this.number,
    required this.answer,
    required this.locked,
    required this.onSelect,
    required this.textController,
    required this.onText,
    required this.look,
    this.scrollController,
    this.flagged = false,
    this.onFlag,
  });

  final ExamQuestion question;
  final int number;
  final dynamic answer;
  final bool locked;
  final ValueChanged<String> onSelect;
  final TextEditingController? textController;
  final ValueChanged<String> onText;
  final QuestionLook look;

  /// Submit look: the card fills its parent and scrolls its content.
  final ScrollController? scrollController;
  final bool flagged;

  /// Shows a flag toggle at the end of the meta row (submit look only).
  final VoidCallback? onFlag;

  bool get _multi => question.type == QuestionType.multi;

  bool _isSelected(String option) =>
      answer is List ? (answer as List).contains(option) : answer == option;

  /// Code / image / hint blocks between the question and the options.
  List<Widget> _blocks() {
    final q = question;
    final lines = cleanCodeLines(q.code);
    var hint = q.hint?.trim();
    // `hint` falls back to an answer `explanation`; never reveal that mid-exam.
    if (hint != null && hint == q.explanation?.trim()) hint = null;
    if (hint != null && hint.isEmpty) hint = null;
    final image = questionHasImage(q) ? q.imageUrl!.trim() : null;
    // 71:3543 diagram header: with an illustration, `codeFileName` is the
    // diagram title and a short `code` (≤ 3 lines) its formula, instead of a
    // separate code block. No title → no header (code renders as usual).
    final title = image != null ? q.codeFileName?.trim() : null;
    final hasHeader = title != null && title.isNotEmpty;
    final formula = hasHeader && lines.isNotEmpty && lines.length <= 3
        ? lines.join('\n')
        : null;
    final code = formula != null ? const <String>[] : lines;
    return [
      if (code.isNotEmpty)
        if (isSelectorCode(q))
          ExamSelectorsCard(lines: code)
        // 70:2803: the submit look shows short code as the light snippet,
        // keeping its line breaks.
        else if (code.length == 1 ||
            (look == QuestionLook.submit && code.length <= 3))
          ExamInlineSnippet(code: code.join('\n'))
        else if (look == QuestionLook.terminal ||
            (look != QuestionLook.canonical && code.length >= 5))
          ExamTerminalCode(
            lines: code,
            fileName: q.codeFileName,
            language: q.codeLanguage,
          )
        else
          ExamCompactCode(
            lines: code,
            fileName: q.codeFileName,
            language: q.codeLanguage,
          ),
      // In the diagram look the hint is the image caption (71:3575).
      if (image != null)
        ExamDiagramCard(
          url: image,
          caption: hint,
          title: hasHeader ? title : null,
          formula: formula,
        ),
      if (hint != null && image == null) ExamHintCard(text: hint),
    ];
  }

  Widget _options({required double gap}) {
    final q = question;
    if (q.type == QuestionType.shortAnswer && textController != null) {
      return ExamAnswerField(
        controller: textController!,
        enabled: !locked,
        onChanged: onText,
      );
    }
    final tiles = <Widget>[
      for (var i = 0; i < q.options.length; i++)
        ExamOptionTile(
          look: look,
          letter: String.fromCharCode(65 + (i % 26)),
          text: q.options[i],
          selected: _isSelected(q.options[i]),
          multi: _multi,
          enabled: !locked,
          onTap: () => onSelect(q.options[i]),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_multi)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Select all that apply',
              style: examInter(
                12,
                FontWeight.w500,
                ExamTokens.textSecondary,
                height: 16,
              ),
            ),
          ),
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          tiles[i],
        ],
      ],
    );
  }

  /// Number badge (exam_question.exact §2.1).
  Widget _badge() {
    final small = number > 99;
    switch (look) {
      case QuestionLook.diagram:
        return Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: ExamTokens.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: examInter(
                small ? 10 : 14,
                FontWeight.w700,
                ExamTokens.primary,
                height: small ? 12 : 20,
              ),
            ),
          ),
        );
      case QuestionLook.submit:
        return Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x5E1D4DA1),
            borderRadius: BorderRadius.circular(8),
            boxShadow: examShadowSm,
          ),
          child: Text(
            '$number',
            style: examInter(
              small ? 11 : 14,
              FontWeight.w700,
              ExamTokens.primary,
              height: 20,
            ),
          ),
        );
      case QuestionLook.canonical:
      case QuestionLook.terminal:
      case QuestionLook.selectors:
        return Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ExamTokens.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$number',
            style: examInter(
              small ? 11 : 14,
              FontWeight.w700,
              look == QuestionLook.canonical
                  ? ExamTokens.onPrimaryContainer
                  : ExamTokens.primary,
              height: 20,
            ),
          ),
        );
    }
  }

  Widget _questionText(String text) {
    final (size, height) = switch (look) {
      QuestionLook.terminal => (18.0, 24.8),
      QuestionLook.submit => (16.0, 26.0),
      _ => (16.0, 22.0),
    };
    final style = examInter(
      size,
      FontWeight.w600,
      ExamTokens.text,
      height: height,
    );
    Widget chip(String c) => switch (look) {
      // 71:3218: LMono 600 13/17.9 on #EDEEEF.
      QuestionLook.diagram => inlineCodeChip(
        c,
        examMono(13, ExamTokens.primary, height: 17.9, weight: FontWeight.w600),
        bg: ExamTokens.surfaceMid,
      ),
      // 71:2897 (18 px question): LMono 600 15/20.6 on #E7E8E9, padding 0/6.
      QuestionLook.terminal => inlineCodeChip(
        c,
        examMono(15, ExamTokens.primary, height: 20.6, weight: FontWeight.w600),
        bg: ExamTokens.surfaceUrgent,
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      // 71:3641: LMono 600 14 on #EDEEEF, padding 0/4.
      _ => inlineCodeChip(
        c,
        examMono(14, ExamTokens.primary, height: 20, weight: FontWeight.w600),
        bg: ExamTokens.surfaceMid,
      ),
    };
    return richInlineCode(text, style, chip);
  }

  Widget _description(String text) => Text(
    text,
    style: examInter(13, FontWeight.w400, ExamTokens.textSecondary, height: 18),
  );

  @override
  Widget build(BuildContext context) {
    final (text, description) = splitQuestionText(question.text);
    final blocks = _blocks();
    final decoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: examShadowSm,
    );

    switch (look) {
      case QuestionLook.canonical:
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          padding: const EdgeInsets.all(16),
          decoration: decoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _badge(),
                  const SizedBox(width: 8),
                  Expanded(child: _questionText(text)),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                _description(description),
              ],
              for (final b in blocks) ...[const SizedBox(height: 12), b],
              // Card gap 12 + options padding-top 4.
              const SizedBox(height: 16),
              _options(gap: 8),
            ],
          ),
        );

      case QuestionLook.diagram:
        return Container(
          // 71:3218: padding 0/16/0/16 (badge flush top, options flush bottom);
          // the 16 px top margin keeps the badge where the canonical layout
          // puts it (frame positions drift ±16 px, exact §1).
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          decoration: decoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _badge(),
                  const SizedBox(width: 4),
                  Expanded(child: _questionText(text)),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                _description(description),
              ],
              for (final b in blocks) ...[const SizedBox(height: 12), b],
              const SizedBox(height: 12),
              _options(gap: 10),
            ],
          ),
        );

      case QuestionLook.terminal:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: decoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _badge(),
                  ),
                  const SizedBox(height: 12),
                  // 72:5871: the heading is a fixed 285 px box in the 326 px row.
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 285),
                      child: _questionText(text),
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 8),
                    _description(description),
                  ],
                  for (final b in blocks) ...[const SizedBox(height: 12), b],
                ],
              ),
            ),
            // Options 16 px below the card (the design overlaps them by 56 px).
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _options(gap: 8),
            ),
          ],
        );

      case QuestionLook.selectors:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: decoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // The design's text starts with a space after the badge.
                    children: [
                      _badge(),
                      const SizedBox(width: 4),
                      Expanded(child: _questionText(text)),
                    ],
                  ),
                  // Card gap 4 + description margin-top 4.
                  if (description != null) ...[
                    const SizedBox(height: 8),
                    _description(description),
                  ],
                  // Card gap 4 + block margin-top 8.
                  for (final b in blocks) ...[const SizedBox(height: 12), b],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _options(gap: 8),
            ),
          ],
        );

      case QuestionLook.submit:
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 28,
              child: Row(
                children: [
                  _badge(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      submitTypeLabel(question.type),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: examInter(
                        12,
                        FontWeight.w600,
                        ExamTokens.textSecondary,
                        height: 16,
                      ),
                    ),
                  ),
                  if (onFlag != null)
                    ExamFlagButton(flagged: flagged, onTap: onFlag!, size: 28),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _questionText(text),
            if (description != null) ...[
              const SizedBox(height: 8),
              _description(description),
            ],
            for (final b in blocks) ...[const SizedBox(height: 16), b],
            const SizedBox(height: 16),
            _options(gap: 10),
          ],
        );
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          clipBehavior: Clip.antiAlias,
          decoration: decoration,
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
            child: content,
          ),
        );
    }
  }
}

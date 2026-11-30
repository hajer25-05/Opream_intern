import 'package:flutter/material.dart';

import '../../../domain/entities/exam.dart';

/// Visual treatment of a question, picked from its content so each kind of
/// question renders like its Figma frame.
enum QuestionLook {
  /// 70:1830 — badge beside the text, short dark code block, grey options
  /// with a solid-primary selected tile.
  canonical,

  /// 72:5712 — long code (≥ 5 lines): badge above an 18 px question,
  /// terminal block with line numbers + Copy, white option cards outside.
  terminal,

  /// 71:3218 — question with an image: diagram card, grey options with a
  /// leading radio and "Selected for submission".
  diagram,

  /// 72:5266 — CSS selectors card and/or options with subtitles: white
  /// option cards with a 32 px letter and trailing check.
  selectors,

  /// 70:2598 — last question (submit state).
  submit,
}

const _selectorLanguages = {
  'selectors',
  'selector',
  'css-selectors',
  'css_selectors',
  'specificity',
};

bool isSelectorCode(ExamQuestion q) =>
    _selectorLanguages.contains((q.codeLanguage ?? '').trim().toLowerCase()) &&
    cleanCodeLines(q.code).isNotEmpty;

bool questionHasImage(ExamQuestion q) {
  final u = (q.imageUrl ?? '').trim();
  return u.startsWith('http') || u.startsWith('assets/');
}

QuestionLook questionLookFor(ExamQuestion q) {
  if (questionHasImage(q)) return QuestionLook.diagram;
  if (isSelectorCode(q) || q.options.any((o) => splitOptionText(o).$2 != null))
    return QuestionLook.selectors;
  if (cleanCodeLines(q.code).length >= 5) return QuestionLook.terminal;
  return QuestionLook.canonical;
}

/// Cleaned code lines (tabs → 2 spaces, leading blank lines dropped).
List<String> cleanCodeLines(String? code) {
  final src = (code ?? '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\t', '  ')
      .trimRight();
  if (src.trim().isEmpty) return const [];
  final lines = src.split('\n');
  while (lines.isNotEmpty && lines.first.trim().isEmpty) {
    lines.removeAt(0);
  }
  return lines;
}

/// "Question\n\nDescription" → (question, description).
(String, String?) splitQuestionText(String text) {
  final t = text.replaceAll('\r\n', '\n');
  final i = t.indexOf('\n\n');
  if (i < 0) return (t.trim(), null);
  final d = t.substring(i + 2).trim();
  return (t.substring(0, i).trim(), d.isEmpty ? null : d);
}

/// "Title\nSubtitle" → (title, subtitle) — option subtitles (72:5266).
(String, String?) splitOptionText(String text) {
  final t = text.replaceAll('\r\n', '\n').trim();
  final i = t.indexOf('\n');
  if (i < 0) return (t, null);
  final s = t.substring(i + 1).trim();
  return (t.substring(0, i).trim(), s.isEmpty ? null : s);
}

/// Splits backtick-delimited `code` spans out of [text].
List<InlineSpan> _inlineSpans(String text, Widget Function(String code) chip) {
  final parts = text.split('`');
  if (parts.length.isEven)
    return [TextSpan(text: text)]; // unbalanced backticks
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty)
        i.isOdd
            ? WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: chip(parts[i]),
              )
            : TextSpan(text: parts[i]),
  ];
}

/// "`<article>`" — an option that is entirely one code span.
String? wholeCodeSpan(String text) {
  final t = text.trim();
  if (t.length > 2 &&
      t.startsWith('`') &&
      t.endsWith('`') &&
      '`'.allMatches(t).length == 2) {
    return t.substring(1, t.length - 1);
  }
  return null;
}

String submitTypeLabel(QuestionType t) => switch (t) {
  QuestionType.mcq => 'Multiple Choice (Single Option)',
  QuestionType.multi => 'Multiple Choice (Multiple Options)',
  QuestionType.trueFalse => 'True / False',
  QuestionType.shortAnswer => 'Short Answer',
};

/// Inline code chip (bg + radius 4).
Widget inlineCodeChip(
  String code,
  TextStyle style, {
  required Color bg,
  EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 4),
}) => Container(
  padding: padding,
  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
  child: Text(code, style: style),
);

Widget richInlineCode(
  String text,
  TextStyle style,
  Widget Function(String) chip, {
  int? maxLines,
}) => Text.rich(
  TextSpan(children: _inlineSpans(text, chip)),
  style: style,
  maxLines: maxLines,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
);

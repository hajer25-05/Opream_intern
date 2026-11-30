import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../shared/widgets/feedback.dart';
import 'exam_take_style.dart';

// ---------------------------------------------------------------------------
// Syntax highlighting
// ---------------------------------------------------------------------------

enum CodeTokenKind {
  comment,
  string,
  number,
  keyword,
  hook,
  call,
  builtin,
  fnName,
  param,
  plain,
}

const _kKeywords = {
  'async',
  'await',
  'function',
  'const',
  'let',
  'var',
  'return',
  'if',
  'else',
  'for',
  'while',
  'do',
  //
  'new',
  'class',
  'import',
  'from',
  'export',
  'default',
  'try',
  'catch',
  'finally',
  'throw',
  'true',
  'false',
  'null',
  'undefined',
  'this',
  'typeof',
  'instanceof',
  'of',
  'in',
  'extends',
  'switch',
  'case',
  'break',
  'continue',
  'def',
  'public',
  'private',
  'protected',
  'static',
  'void',
  'int',
  'final',
};

const _kBuiltins = {
  'fetch',
  'console',
  'setTimeout',
  'setInterval',
  'clearTimeout',
  'require',
  'parseInt',
  'parseFloat',
  //
  'Promise',
  'JSON',
  'Object',
  'Array',
  'Math',
  'print',
  'len',
  'alert',
};

final _tokenRe = RegExp(
  r'''(//[^\n]*|/\*[\s\S]*?\*/|#[^\n]*)|('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*"|`(?:[^`\\]|\\.)*`)|(\b\d+(?:\.\d+)?\b)|([A-Za-z_$][\w$]*)''',
);

/// Tokenises one source line ([inParams] carries `function f(` state).
List<(String, CodeTokenKind)> _tokenize(String src) {
  final out = <(String, CodeTokenKind)>[];
  var last = 0;
  var afterFunction = false;
  var inParams = false;
  for (final m in _tokenRe.allMatches(src)) {
    if (m.start > last) {
      final gap = src.substring(last, m.start);
      out.add((gap, CodeTokenKind.plain));
      if (inParams && gap.contains(')')) inParams = false;
    }
    final t = m.group(0)!;
    CodeTokenKind kind;
    if (m.group(1) != null) {
      // `#` starts a comment only at line start (Python/shell); else it's code.
      kind = t.startsWith('#') && src.substring(0, m.start).trim().isNotEmpty
          ? CodeTokenKind.plain
          : CodeTokenKind.comment;
    } else if (m.group(2) != null) {
      kind = CodeTokenKind.string;
    } else if (m.group(3) != null) {
      kind = CodeTokenKind.number;
    } else {
      final rest = src.substring(m.end).trimLeft();
      final called = rest.startsWith('(');
      final dotted = m.start > 0 && src[m.start - 1] == '.';
      if (_kKeywords.contains(t)) {
        kind = CodeTokenKind.keyword;
      } else if (afterFunction) {
        kind = CodeTokenKind.fnName;
      } else if (inParams) {
        kind = CodeTokenKind.param;
      } else if (_kBuiltins.contains(t) || (dotted && called)) {
        kind = CodeTokenKind.builtin;
      } else if (called && RegExp(r'^use[A-Z]').hasMatch(t)) {
        kind = CodeTokenKind.hook;
      } else if (called) {
        kind = CodeTokenKind.call;
      } else {
        kind = CodeTokenKind.plain;
      }
      if (afterFunction) {
        afterFunction = false;
        inParams = called;
      }
      if (t == 'function' || t == 'def') afterFunction = true;
    }
    out.add((t, kind));
    last = m.end;
  }
  if (last < src.length) out.add((src.substring(last), CodeTokenKind.plain));
  return out;
}

TextSpan highlightCodeLine(
  String line,
  TextStyle? Function(CodeTokenKind kind, String text) palette,
) => TextSpan(
  children: [
    for (final (t, k) in _tokenize(line))
      TextSpan(text: t, style: palette(k, t)),
  ],
);

/// 72:5712 terminal palette (exact §3.2b).
TextStyle? terminalCodePalette(CodeTokenKind k, String t) => switch (k) {
  CodeTokenKind.keyword when t == 'function' => const TextStyle(
    color: Color(0xFF67E8F9),
  ),
  CodeTokenKind.keyword => const TextStyle(color: Color(0xFF93C5FD)),
  CodeTokenKind.builtin => const TextStyle(color: Color(0xFF67E8F9)),
  CodeTokenKind.fnName ||
  CodeTokenKind.call ||
  CodeTokenKind.hook => const TextStyle(color: Color(0xFFFDE047)),
  CodeTokenKind.param => const TextStyle(color: Color(0xFFFDBA74)),
  CodeTokenKind.string => const TextStyle(color: Color(0xFF86EFAC)),
  CodeTokenKind.number => const TextStyle(color: Color(0xFFFB923C)),
  CodeTokenKind.comment => const TextStyle(
    color: Color(0x66F0F1F2),
    fontStyle: FontStyle.italic,
  ),
  CodeTokenKind.plain => null,
};

/// 70:1830 palette (hook #6FFBBE, call #DAE2FD, comment italic) completed
/// with 71:3641 (`const` #DAE2FD, strings #6FFBBE, `new` #FFDAD6).
TextStyle? compactCodePalette(CodeTokenKind k, String t) => switch (k) {
  CodeTokenKind.keyword when t == 'new' => const TextStyle(
    color: Color(0xFFFFDAD6),
  ),
  CodeTokenKind.keyword => const TextStyle(color: Color(0xFFDAE2FD)),
  CodeTokenKind.hook ||
  CodeTokenKind.string => const TextStyle(color: ExamTokens.successContainer),
  CodeTokenKind.call ||
  CodeTokenKind.fnName ||
  CodeTokenKind.builtin => const TextStyle(color: Color(0xFFDAE2FD)),
  CodeTokenKind.number => const TextStyle(color: Color(0xFFFFDAD6)),
  CodeTokenKind.comment => const TextStyle(
    color: Color(0xFFC2C6D8),
    fontStyle: FontStyle.italic,
  ),
  CodeTokenKind.param || CodeTokenKind.plain => null,
};

// ---------------------------------------------------------------------------
// Content blocks (exam_question.exact §3)
// ---------------------------------------------------------------------------

String defaultCodeFileName(String? language) {
  final l = (language ?? '').toLowerCase();
  const ext = {
    'javascript': 'js',
    'js': 'js',
    'jsx': 'jsx',
    'typescript': 'ts',
    'ts': 'ts',
    'tsx': 'tsx',
    //
    'python': 'py',
    'py': 'py',
    'dart': 'dart',
    'java': 'java',
    'css': 'css',
    'html': 'html',
    'sql': 'sql',
  };
  final e = ext[l];
  return e == null ? (l.isEmpty ? 'snippet' : l) : 'snippet.$e';
}

void copyExamText(
  BuildContext context,
  String text, {
  String message = 'Code copied to clipboard',
}) {
  Clipboard.setData(ClipboardData(text: text));
  showMessage(context, message);
}

Widget codeDot(double size, Color color) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
);

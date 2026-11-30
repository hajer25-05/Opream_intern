import 'package:flutter/material.dart';

import '../../../../../shared/widgets/figma_icon.dart';
import 'exam_code_support.dart';
import 'exam_take_style.dart';

enum _SelKind { id, cls, pseudo, element, combinator }

/// Splits a CSS selector into coloured parts; adjacent element names merge
/// ("ul li"), as in 72:5369.
List<(String, _SelKind)> _selectorParts(String selector) {
  final re = RegExp(
    r'''(#[\w-]+)|(\.[\w-]+)|(\[[^\]]*\])|(::?[\w-]+(?:\([^)]*\))?)|([>+~])|([\w*-]+)''',
  );
  final out = <(String, _SelKind)>[];
  var lastEnd = -1;
  for (final m in re.allMatches(selector)) {
    final t = m.group(0)!;
    final kind = m.group(1) != null
        ? _SelKind.id
        : (m.group(2) != null || m.group(3) != null)
        ? _SelKind.cls
        : m.group(4) != null
        ? _SelKind.pseudo
        : m.group(5) != null
        ? _SelKind.combinator
        : _SelKind.element;
    final prev = out.isEmpty ? null : out.last.$2;
    if (kind == _SelKind.element && prev == _SelKind.element) {
      out[out.length - 1] = ('${out.last.$1} $t', kind); // "ul li"
    } else if (kind == _SelKind.cls &&
        prev == _SelKind.cls &&
        m.start == lastEnd) {
      out[out.length - 1] = ('${out.last.$1}$t', kind); // ".modal.show"
    } else {
      out.add((t, kind));
    }
    lastEnd = m.end;
  }
  return out;
}

/// 72:5361 "Code Visual Display Box" — CSS selectors to compare. Each code
/// line is "Label: selector" (label optional).
class ExamSelectorsCard extends StatelessWidget {
  const ExamSelectorsCard({super.key, required this.lines});

  final List<String> lines;

  static const _specUrl = 'https://www.w3.org/TR/selectors-3/#specificity';

  @override
  Widget build(BuildContext context) {
    TextStyle part(_SelKind k) => switch (k) {
      _SelKind.id => examInter(
        12,
        FontWeight.w700,
        ExamTokens.primaryBright,
        height: 16,
      ),
      _SelKind.cls => examInter(
        12,
        FontWeight.w600,
        ExamTokens.success,
        height: 16,
      ),
      _SelKind.pseudo => examInter(
        12,
        FontWeight.w600,
        ExamTokens.error,
        height: 16,
      ),
      _SelKind.element => examInter(
        12,
        FontWeight.w600,
        ExamTokens.text,
        height: 16,
      ),
      _SelKind.combinator => examInter(
        12,
        FontWeight.w600,
        ExamTokens.textSecondary,
        height: 16,
      ),
    };
    final rows = <Widget>[];
    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final colon = line.indexOf(': ');
      final label = colon > 0 ? line.substring(0, colon + 1) : null;
      final selector = colon > 0 ? line.substring(colon + 2) : line;
      rows.add(
        Wrap(
          spacing: 8,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (label != null)
              Text(
                label,
                style: examInter(
                  12,
                  FontWeight.w600,
                  ExamTokens.textSecondary,
                  height: 16,
                ),
              ),
            for (final (t, k) in _selectorParts(selector))
              Text(t, style: part(k)),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ExamTokens.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const FigmaIcon(
                  '$examQuestionAsset/braces.svg',
                  width: 11.67,
                  height: 9.33,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'EVALUATION SELECTORS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: examInter(
                      11,
                      FontWeight.w500,
                      ExamTokens.textSecondary,
                      height: 14,
                      ls: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  link: true,
                  label: 'CSS3 Specification, copy link',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: () => copyExamText(
                      context,
                      _specUrl,
                      message: 'Specification link copied',
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        'CSS3 Specification',
                        style: examInter(
                          11,
                          FontWeight.w500,
                          ExamTokens.primaryBright,
                          height: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            rows[i],
          ],
        ],
      ),
    );
  }
}

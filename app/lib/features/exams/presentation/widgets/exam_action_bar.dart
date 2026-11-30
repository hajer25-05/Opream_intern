import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import 'exam_intro_tokens.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/exam.dart';
import '../providers/exam_intro_status.dart';

String _shortName(AppUser? user) {
  if (user == null) return 'the candidate';
  final parts = user.fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'the candidate';
  return parts.take(2).join(' ');
}

void _showGuidelines(BuildContext context) {
  const rules = [
    'Take the assessment alone, without help from other people or AI tools.',
    'Do not leave or refresh the exam screen; your answers are autosaved as you go.',
    'The timer starts when you open the exam and cannot be paused.',
    'When the time runs out your current answers are submitted automatically.',
    'Copying, sharing or recording the questions is a breach of academic integrity.',
  ];
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NUB Academic Examination Guidelines',
              style: TextStyle(
                fontSize: 16,
                height: 22 / 16,
                fontWeight: FontWeight.w600,
                color: introOnSurface,
              ),
            ),
            const SizedBox(height: 12),
            for (final r in rules)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6, right: 8),
                      child: CircleAvatar(
                        radius: 2.5,
                        backgroundColor: introPrimary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        r,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 18 / 13,
                          color: introTextSecondary,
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
  );
}

class ExamActionBar extends StatefulWidget {
  const ExamActionBar({
    super.key,
    required this.exam,
    required this.user,
    required this.availability,
    required this.agreed,
    required this.onAgreedChanged,
    required this.onStart,
  });

  final Exam exam;
  final AppUser? user;
  final ExamAvailability availability;
  final bool agreed;
  final ValueChanged<bool> onAgreedChanged;
  final VoidCallback onStart;

  @override
  State<ExamActionBar> createState() => _ExamActionBarState();
}

class _ExamActionBarState extends State<ExamActionBar> {
  late final TapGestureRecognizer _linkTap = TapGestureRecognizer()
    ..onTap = () => _showGuidelines(context);

  @override
  void dispose() {
    _linkTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submitted = widget.availability == ExamAvailability.submitted;
    final available = widget.availability == ExamAvailability.available;
    final enabled = submitted || (available && widget.agreed);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!submitted) ...[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => widget.onAgreedChanged(!widget.agreed),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: widget.agreed
                          ? introPrimary
                          : introSurfaceContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: widget.agreed
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.25,
                        color: introOnSurface,
                      ),
                      children: [
                        const TextSpan(
                          text: 'I hereby confirm my identity as ',
                        ),
                        TextSpan(
                          text: _shortName(widget.user),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: introPrimary,
                          ),
                        ),
                        const TextSpan(
                          text: ' and agree to adhere strictly to the ',
                        ),
                        TextSpan(
                          text: 'NUB Academic Examination Guidelines',
                          recognizer: _linkTap,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: introTextSecondary,
                            decorationThickness: 1,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Material(
            color: introPrimary,
            borderRadius: BorderRadius.circular(12),
            shadowColor: const Color(0x0D000000),
            elevation: 1,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: enabled ? widget.onStart : null,
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        submitted
                            ? 'View Result'
                            : _ctaLabel(widget.availability),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (!submitted && widget.exam.durationMinutes > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          Fmt.countdown(
                            Duration(minutes: widget.exam.durationMinutes),
                          ),
                          style: const TextStyle(
                            fontSize: 11,
                            height: 14 / 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    const FigmaIcon(
                      '$introAssets/arrow_right.svg',
                      width: 12,
                      height: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _ctaLabel(ExamAvailability a) => switch (a) {
    ExamAvailability.upcoming => 'Opens Soon',
    ExamAvailability.closed => 'Assessment Closed',
    ExamAvailability.unavailable => 'Unavailable',
    _ => 'Start Assessment',
  };
}

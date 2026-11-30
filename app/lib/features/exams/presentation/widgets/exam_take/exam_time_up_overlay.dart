import 'package:flutter/material.dart';

import 'exam_primary_button.dart';
import 'exam_take_style.dart';

/// Time-up overlay (not in Figma): blocking "Submitting…" / "Retry".
class ExamTimeUpOverlay extends StatelessWidget {
  const ExamTimeUpOverlay({
    super.key,
    required this.submitting,
    required this.attempt,
    required this.answered,
    required this.total,
    required this.onRetry,
    required this.onExit,
    required this.maxAttempts,
  });

  /// While false the overlay always offers Retry / Exit, so it can never sit
  /// on a spinner with no way out.
  final bool submitting;
  final int attempt;
  final int answered;
  final int total;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  /// Total automatic submit attempts (for the retry copy).
  final int maxAttempts;

  @override
  Widget build(BuildContext context) {
    final showFailure = !submitting;
    final title = showFailure ? 'Submission failed' : 'Submitting…';
    final message = showFailure
        ? 'Time is up, but we couldn\'t submit your answers ($answered/$total answered). They are saved on '
              'this device — check your connection and retry.'
        : attempt == 0
        ? 'Time is up. Your answers ($answered/$total answered) are being submitted.'
        : 'Connection problem — retrying (attempt ${attempt + 1} of $maxAttempts)…';
    return Stack(
      children: [
        const ModalBarrier(dismissible: false, color: Color(0x80191C1D)),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Semantics(
                liveRegion: true,
                scopesRoute: true,
                explicitChildNodes: true,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: showFailure
                                  ? ExamTokens.errorContainer
                                  : ExamTokens.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: showFailure
                                ? const Icon(
                                    Icons.cloud_off_outlined,
                                    size: 26,
                                    color: ExamTokens.error,
                                  )
                                : const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: ExamTokens.primary,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: examInter(
                            18,
                            FontWeight.w600,
                            ExamTokens.text,
                            height: 24,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: examInter(
                            14,
                            FontWeight.w400,
                            ExamTokens.textSecondary,
                            height: 20,
                          ),
                        ),
                        if (showFailure) ...[
                          const SizedBox(height: 20),
                          ExamPrimaryButton(
                            label: 'Retry',
                            icon: const Icon(
                              Icons.refresh,
                              size: 18,
                              color: Colors.white,
                            ),
                            onPressed: onRetry,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: onExit,
                            style: TextButton.styleFrom(
                              foregroundColor: ExamTokens.primary,
                              minimumSize: const Size.fromHeight(44),
                            ),
                            child: Text(
                              'Exit and retry later',
                              style: examInter(
                                14,
                                FontWeight.w600,
                                ExamTokens.primary,
                                height: 20,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

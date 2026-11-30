import 'package:flutter/material.dart';

/// Body of the last question (70:2598): fixed progress + card filling down to
/// the two buttons; only the card content scrolls.
class ExamSubmitLayout extends StatelessWidget {
  const ExamSubmitLayout({
    super.key,
    required this.progress,
    required this.question,
    required this.submitBar,
  });

  final Widget progress;
  final Widget question;
  final Widget submitBar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              progress,
              Expanded(child: question),
            ],
          ),
        ),
      ),
      submitBar,
    ],
  );
}

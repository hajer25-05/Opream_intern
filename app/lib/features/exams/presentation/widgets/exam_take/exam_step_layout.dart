import 'package:flutter/material.dart';

/// Body of a regular question (70:1830): progress + question scroll under
/// the floating action bar.
class ExamStepLayout extends StatelessWidget {
  const ExamStepLayout({
    super.key,
    required this.scrollController,
    required this.progress,
    required this.question,
    required this.navBar,
  });

  final ScrollController scrollController;
  final Widget progress;
  final Widget question;
  final Widget navBar;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            controller: scrollController,
            // Room for the floating 72 px action bar + the card's 12 px margin.
            padding: EdgeInsets.only(top: 64, bottom: 72 + 12 + inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [progress, question],
            ),
          ),
        ),
        PositionedDirectional(start: 0, end: 0, bottom: 0, child: navBar),
      ],
    );
  }
}

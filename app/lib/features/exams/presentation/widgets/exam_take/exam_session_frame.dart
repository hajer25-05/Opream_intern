import 'package:flutter/material.dart';

import 'exam_take_header.dart';

/// Chrome of a running exam: back interception, white scaffold, the floating
/// [ExamTakeHeader] over [body], and an optional blocking [overlay]
/// (time-up) covering everything.
class ExamSessionFrame extends StatelessWidget {
  const ExamSessionFrame({
    super.key,
    required this.body,
    required this.onBack,
    this.overlay,
  });

  final Widget body;

  /// Header back button and system back (the route itself never pops).
  final VoidCallback onBack;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final overlay = this.overlay;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Positioned.fill(child: body),
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    end: 0,
                    child: ExamTakeHeader(onBack: onBack),
                  ),
                ],
              ),
            ),
            if (overlay != null) Positioned.fill(child: overlay),
          ],
        ),
      ),
    );
  }
}

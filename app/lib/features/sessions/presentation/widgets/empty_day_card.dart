import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'session_buttons.dart';
import 'session_tokens.dart';

class EmptyDayCard extends StatelessWidget {
  const EmptyDayCard({
    super.key,
    required this.message,
    required this.onAction,
    this.actionLabel,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: msShadowMd,
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: msChipBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_available_outlined,
                size: 22,
                color: msBlue,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: msT(14, FontWeight.w500, msMuted, lh: 20),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              SessionSmallButton(
                label: actionLabel!,
                icon: const FigmaIcon(
                  '$msA/availability_clock.svg',
                  width: 13.3,
                  height: 13.3,
                  color: msOnContainer,
                ),
                background: msContainer,
                foreground: msOnContainer,
                onTap: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

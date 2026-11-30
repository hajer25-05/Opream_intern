import 'package:flutter/material.dart';

import 'session_tokens.dart';

// ---------------------------------------------------------------------------
// "Today" row + featured card
// ---------------------------------------------------------------------------
class SessionsDayRow extends StatelessWidget {
  const SessionsDayRow({super.key, required this.title, this.pill});

  final String title;
  final String? pill;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 22,
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: msTodayBlue,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: msT(16, FontWeight.w600, msInk, lh: 22),
              ),
            ),
            if (pill != null)
              Container(
                height: 18,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: msPinkPill,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  pill!,
                  maxLines: 1,
                  style: msT(11, FontWeight.w600, msTodayBlue, lh: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

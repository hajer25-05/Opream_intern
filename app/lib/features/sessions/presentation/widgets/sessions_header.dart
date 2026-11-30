import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'session_tokens.dart';

// ---------------------------------------------------------------------------
// Header (Figma: bell x333 y+0, greeting y+6, Availability y+28–60, location row y+44–60)
// ---------------------------------------------------------------------------
class SessionsHeader extends StatelessWidget {
  const SessionsHeader({
    super.key,
    required this.greeting,
    required this.location,
    required this.onBell,
    required this.onAvailability,
  });

  final String greeting;
  final String? location;
  final VoidCallback onBell;
  final VoidCallback onAvailability;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 33),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 24,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(top: 6),
                    child: Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // Intrinsic line height (Figma lh "auto").
                      style: msT(16, FontWeight.w600, Colors.black),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Notifications',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onBell,
                    child: const FigmaIcon(msBell, width: 24, height: 24),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            // Availability's right edge is x321 (69 from the frame edge).
            padding: const EdgeInsetsDirectional.only(end: 36),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if ((location ?? '').isNotEmpty) ...[
                  const FigmaIcon('$msA/location.svg', width: 13.5, height: 15),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      location!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: msT(12, FontWeight.w600, msMuted, lh: 16),
                    ),
                  ),
                  const SizedBox(width: 8),
                ] else
                  const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: msShadow5,
                  ),
                  child: Material(
                    color: msGrey1,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onAvailability,
                      child: SizedBox(
                        height: 32,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const FigmaIcon(
                                '$msA/availability_clock.svg',
                                width: 15,
                                height: 15,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Availability',
                                style: msT(14, FontWeight.w600, msBlue, lh: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'take_attendance_tokens.dart';

class TakeAttendanceInstructionBox extends StatelessWidget {
  const TakeAttendanceInstructionBox({super.key, required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: taGrey3,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.qr_code_scanner_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The bundled Inter subset has no "→" glyph, so draw the arrow.
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Ask students to open Opream '),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 1),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: taInk,
                            ),
                          ),
                        ),
                        const TextSpan(text: ' Check in and scan this code'),
                      ],
                    ),
                    semanticsLabel:
                        'Ask students to open Opream, then Check in, and scan this code',
                    style: taText(14, FontWeight.w600, taInk, height: 19 / 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    online
                        ? 'Online session — students can check in without location. '
                              'Check-ins more than 10 min after the start are marked Late.'
                        : 'Location is verified against the branch geofence. '
                              'Check-ins more than 10 min after the start are marked Late.',
                    style: taText(
                      12,
                      FontWeight.w400,
                      taMuted,
                      height: 17 / 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

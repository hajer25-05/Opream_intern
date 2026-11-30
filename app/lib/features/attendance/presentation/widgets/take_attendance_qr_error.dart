import 'package:flutter/material.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import 'take_attendance_tokens.dart';
import 'take_attendance_ticker.dart';
import 'take_attendance_small_button.dart';

class TakeAttendanceQrError extends StatelessWidget {
  const TakeAttendanceQrError({
    super.key,
    required this.error,
    required this.onRetry,
    required this.clock,
    this.retryAt,
  });

  final AppException error;
  final VoidCallback onRetry;
  final DateTime Function() clock;

  /// When set, an automatic retry is scheduled at this time.
  final DateTime? retryAt;

  @override
  Widget build(BuildContext context) {
    final (icon, title, body) = switch (error.statusCode) {
      403 => (
        Icons.lock_outline_rounded,
        'Not allowed',
        'Only the mentor of this session can display its check-in code.',
      ),
      422 ||
      409 => (Icons.event_busy_outlined, 'Check-in is not open', error.message),
      _ when error.isNetwork || error.code == 'OFFLINE' => (
        Icons.wifi_off_rounded,
        "You're offline",
        error.message,
      ),
      _ => (Icons.qr_code_2_rounded, "Couldn't load the code", error.message),
    };
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 216),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: taGrey3,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: taAbsentBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: taDanger),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: taText(16, FontWeight.w600, taInk),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: taText(13, FontWeight.w400, taMuted, height: 18 / 13),
          ),
          if (retryAt != null) ...[
            const SizedBox(height: 6),
            TakeAttendanceTicker(
              builder: (_) => Text(
                'Retrying automatically in ${fmtCountdown(retryAt!.difference(clock()))}',
                textAlign: TextAlign.center,
                style: taText(12, FontWeight.w500, taMuted),
              ),
            ),
          ],
          const SizedBox(height: 14),
          TakeAttendanceSmallButton(
            label: 'Try again',
            icon: Icons.refresh_rounded,
            background: AppColors.primary,
            foreground: Colors.white,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}

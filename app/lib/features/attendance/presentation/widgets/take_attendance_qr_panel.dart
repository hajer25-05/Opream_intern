import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/session_qr_code.dart';
import 'take_attendance_qr_countdown.dart';
import 'take_attendance_qr_error.dart';
import 'take_attendance_qr_image.dart';
import 'take_attendance_qr_token.dart';
import 'take_attendance_small_button.dart';
import 'take_attendance_ticker.dart';
import 'take_attendance_tokens.dart';

/// The "Live check-in code" card of the QR tab: status line, the code (or an
/// error / loading placeholder), the refresh countdown and the retry notice.
class TakeAttendanceQrPanel extends StatelessWidget {
  const TakeAttendanceQrPanel({
    super.key,
    required this.qr,
    required this.token,
    required this.now,
    required this.clock,
    required this.onRefresh,
    this.scheduledRetryAt,
  });

  final AsyncValue<SessionQrCode> qr;
  final TakeAttendanceQrToken? token;
  final DateTime now;
  final DateTime Function() clock;
  final VoidCallback onRefresh;

  /// Time of the scheduled automatic retry (used only while the call failed).
  final DateTime? scheduledRetryAt;

  @override
  Widget build(BuildContext context) {
    final token = this.token;
    final expired = token == null || !token.rotateAt.isAfter(now);
    final error = qr.hasError && !qr.isLoading
        ? toAppException(qr.error!)
        : null;
    final retryAt = error != null ? scheduledRetryAt : null;
    Widget qrBody;
    if (error != null && expired) {
      qrBody = TakeAttendanceQrError(
        error: error,
        onRetry: onRefresh,
        retryAt: retryAt,
        clock: clock,
      );
    } else if (token == null && qr.isLoading) {
      qrBody = const SizedBox(
        width: 216,
        height: 216,
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    } else if (token == null) {
      qrBody = TakeAttendanceQrError(
        error: AppException(
          'The server returned no check-in code for this session.',
        ),
        onRetry: onRefresh,
        clock: clock,
      );
    } else {
      qrBody = TakeAttendanceQrImage(
        token: token,
        dimmed: qr.isLoading && expired,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: taCardDecoration(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: error != null ? taDanger : taLiveGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    error != null
                        ? 'Check-in code unavailable'
                        : 'Live check-in code',
                    style: taText(14, FontWeight.w600, taInk),
                  ),
                ),
                if (token != null && token.periodKnown)
                  Text(
                    'Rotates every ${fmtPeriod(token.period)}',
                    style: taText(12, FontWeight.w500, taMuted),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            qrBody,
            if (token != null && !(error != null && expired)) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TakeAttendanceQrCountdown(
                      token: token,
                      busy: qr.isLoading,
                      clock: clock,
                    ),
                  ),
                  TakeAttendanceSmallButton(
                    label: 'Refresh',
                    icon: Icons.refresh_rounded,
                    background: taChipBg,
                    foreground: taOnContainer,
                    onTap: qr.isLoading ? null : onRefresh,
                  ),
                ],
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                TakeAttendanceTicker(
                  enabled: retryAt != null,
                  builder: (_) => Text(
                    "Couldn't refresh: ${error.message}"
                    '${retryAt == null ? '' : ' Retrying in ${fmtCountdown(retryAt.difference(clock()))}.'}',
                    textAlign: TextAlign.center,
                    style: taText(12, FontWeight.w500, taDanger),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

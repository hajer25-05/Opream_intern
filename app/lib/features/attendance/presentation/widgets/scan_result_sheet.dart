import 'package:flutter/material.dart';

import 'student_attendance_common.dart';

enum ScanLocChoice { retry, withoutGps, cancel }

enum ScanErrAction { rescan, retrySubmit, leave }

enum ScanTone { success, error, warning, info }

class ScanResultSheet extends StatelessWidget {
  const ScanResultSheet._({
    required this.tone,
    required this.icon,
    required this.title,
    required this.message,
    required this.primary,
    this.primaryAction = ScanErrAction.rescan,
    this.secondary,
    this.secondaryAction = ScanErrAction.leave,
    this.late = false,
  });

  factory ScanResultSheet.success({required String time, required bool late}) =>
      ScanResultSheet._(
        tone: ScanTone.success,
        icon: Icons.check_rounded,
        title: "You're checked in · $time",
        message: late
            ? 'You checked in more than 10 minutes after the session started.'
            : 'Have a great session! Remember to check out when it ends.',
        primary: 'Done',
        primaryAction: ScanErrAction.leave,
        late: late,
      );

  factory ScanResultSheet.error({
    required String title,
    required String message,
    required String primary,
    IconData icon = Icons.qr_code_2_rounded,
    ScanTone tone = ScanTone.error,
    ScanErrAction primaryAction = ScanErrAction.rescan,
    String? secondary,
    ScanErrAction secondaryAction = ScanErrAction.leave,
  }) => ScanResultSheet._(
    tone: tone,
    icon: icon,
    title: title,
    message: message,
    primary: primary,
    primaryAction: primaryAction,
    secondary: secondary,
    secondaryAction: secondaryAction,
  );

  /// The sheet for a classified check-in failure ([message] is the server's
  /// own text, used for [CheckInError.other]).
  factory ScanResultSheet.forError(
    CheckInError kind,
    String message,
  ) => switch (kind) {
    CheckInError.qrExpired => ScanResultSheet.error(
      title: 'QR code expired',
      message:
          'This QR code has expired. Ask your mentor to show the new code.',
      primary: 'Scan again',
    ),
    CheckInError.location => ScanResultSheet.error(
      icon: Icons.wrong_location_outlined,
      title: 'Outside the training location',
      message:
          'You seem to be outside the training location. Move inside the branch and scan again.',
      primary: 'Scan again',
      secondary: 'Back to attendance',
    ),
    CheckInError.alreadyCheckedIn => ScanResultSheet.error(
      icon: Icons.how_to_reg_outlined,
      tone: ScanTone.info,
      title: 'Already checked in',
      message: "You're already checked in for this session.",
      primary: 'Back to attendance',
      primaryAction: ScanErrAction.leave,
    ),
    CheckInError.offline => ScanResultSheet.error(
      icon: Icons.wifi_off_rounded,
      title: "You're offline",
      message: 'No internet connection — check-in needs connectivity.',
      primary: 'Try again',
      primaryAction: ScanErrAction.retrySubmit,
      secondary: 'Scan again',
      secondaryAction: ScanErrAction.rescan,
    ),
    CheckInError.other => ScanResultSheet.error(
      title: "Couldn't check you in",
      message: message,
      primary: 'Scan again',
    ),
  };

  final ScanTone tone;
  final IconData icon;
  final String title;
  final String message;
  final String primary;
  final ScanErrAction primaryAction;
  final String? secondary;
  final ScanErrAction secondaryAction;
  final bool late;

  @override
  Widget build(BuildContext context) => ScanSheetBody(
    icon: icon,
    tone: tone,
    title: title,
    badge: late ? 'Marked Late' : null,
    message: message,
    primary: primary,
    onPrimary: () => Navigator.pop(context, primaryAction),
    secondary: secondary,
    onSecondary: secondary == null
        ? null
        : () => Navigator.pop(context, secondaryAction),
  );
}

class ScanSheetBody extends StatelessWidget {
  const ScanSheetBody({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.message,
    required this.primary,
    required this.onPrimary,
    this.badge,
    this.secondary,
    this.onSecondary,
  });

  final IconData icon;
  final ScanTone tone;
  final String title;
  final String message;
  final String? badge;
  final String primary;
  final VoidCallback onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (tone) {
      ScanTone.success => (kAttGreen, kAttGreenBg),
      ScanTone.error => (kAttRed, kAttRedBg),
      ScanTone.warning => (kAttAmber, kAttAmberBg),
      ScanTone.info => (kAttPrimary, kAttChipBg),
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: kAttTrack,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 38, color: fg),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: kAttInk,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: kAttAmberBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kAttAmber,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: kAttMuted,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 53,
              width: double.infinity,
              child: FilledButton(
                onPressed: onPrimary,
                style: FilledButton.styleFrom(
                  backgroundColor: kAttPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
                child: Text(primary),
              ),
            ),
            if (secondary != null) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: onSecondary,
                style: TextButton.styleFrom(foregroundColor: kAttPrimary),
                child: Text(
                  secondary!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const _scanSheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
);

/// Shows a check-in result sheet; resolves with the chosen error action.
Future<ScanErrAction?> showScanResultSheet(
  BuildContext context,
  ScanResultSheet sheet,
) => showModalBottomSheet<ScanErrAction>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  shape: _scanSheetShape,
  builder: (_) => sheet,
);

/// Asks what to do when GPS is unavailable.
Future<ScanLocChoice> showScanLocationSheet(
  BuildContext context, {
  required LocationIssue issue,
  required bool online,
}) async {
  final settings =
      issue == LocationIssue.deniedForever ||
      issue == LocationIssue.servicesOff;
  final choice = await showModalBottomSheet<ScanLocChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: _scanSheetShape,
    builder: (ctx) => ScanSheetBody(
      icon: Icons.location_off_outlined,
      tone: ScanTone.warning,
      title: 'Location needed',
      message: online
          ? '${locationIssueText(issue)}\n\nThis is an online session, so you can also continue without GPS.'
          : locationIssueText(issue),
      primary: 'Try again',
      onPrimary: () async {
        if (settings) await openLocationFix(issue);
        if (ctx.mounted) Navigator.pop(ctx, ScanLocChoice.retry);
      },
      secondary: online ? 'Continue without location' : 'Cancel',
      onSecondary: () => Navigator.pop(
        ctx,
        online ? ScanLocChoice.withoutGps : ScanLocChoice.cancel,
      ),
    ),
  );
  return choice ?? ScanLocChoice.cancel;
}

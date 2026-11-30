import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'student_attendance_common.dart';

// Camera-layer overlays of the QR scan screen: the dimmed scan window, the
// "busy" veil and the camera-error panel.

class AttScanWindowPainter extends CustomPainter {
  AttScanWindowPainter(this.window);

  final Rect window;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(window, const Radius.circular(24));
    final scrim = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(rrect),
    );
    canvas.drawPath(scrim, Paint()..color = const Color(0x99000000));

    // Corner brackets.
    const len = 34.0;
    const r = 24.0;
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final l = window.left, t = window.top, rt = window.right, b = window.bottom;
    canvas.drawPath(
      Path()
        ..moveTo(l, t + len)
        ..lineTo(l, t + r)
        ..arcToPoint(Offset(l + r, t), radius: const Radius.circular(r))
        ..lineTo(l + len, t),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(rt - len, t)
        ..lineTo(rt - r, t)
        ..arcToPoint(Offset(rt, t + r), radius: const Radius.circular(r))
        ..lineTo(rt, t + len),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(rt, b - len)
        ..lineTo(rt, b - r)
        ..arcToPoint(Offset(rt - r, b), radius: const Radius.circular(r))
        ..lineTo(rt - len, b),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(l + len, b)
        ..lineTo(l + r, b)
        ..arcToPoint(Offset(l, b - r), radius: const Radius.circular(r))
        ..lineTo(l, b - len),
      p,
    );
  }

  @override
  bool shouldRepaint(AttScanWindowPainter old) => old.window != window;
}

class ScanBusy extends StatelessWidget {
  const ScanBusy({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: ColoredBox(
      color: const Color(0xB3000000),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

class ScanCameraError extends StatelessWidget {
  const ScanCameraError({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onManual,
  });

  final MobileScannerException error;
  final VoidCallback onRetry;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: const Color(0xFF14171C),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 0, 32, 160),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                denied
                    ? Icons.no_photography_outlined
                    : Icons.videocam_off_outlined,
                size: 48,
                color: Colors.white70,
              ),
              const SizedBox(height: 16),
              Text(
                denied ? 'Camera access needed' : 'Camera unavailable',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                denied
                    ? "Allow camera access so you can scan your mentor's QR code. You can also enter the code manually."
                    : "We couldn't start the camera. Try again, or enter the code manually.",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Color(0xCCFFFFFF),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: kAttPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Try again',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (denied)
                    OutlinedButton(
                      onPressed: () async {
                        try {
                          await Geolocator.openAppSettings();
                        } catch (_) {}
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Open settings',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Space reserved around the window: top bar (8 + 44 + gap), instruction
// block below the window, and the white bottom panel.
const _kTopBarH = 60.0;
const _kInstructionH = 104.0;
const _kBottomPanelH = 150.0;

/// The scan window: as large as fits (max 270) between the top bar and the
/// instruction text + bottom panel, centred near 38% of the height but never
/// under the top bar, so short phones don't overlap.
Rect scanWindowFor(Size size, EdgeInsets pad) {
  final top = pad.top + _kTopBarH;
  final bottom = size.height - pad.bottom - _kBottomPanelH - _kInstructionH;
  final side = [
    size.width - 96,
    270.0,
    bottom - top,
  ].reduce((a, b) => a < b ? a : b).clamp(140.0, 270.0);
  final minCy = top + side / 2;
  final maxCy = bottom - side / 2;
  final cy = maxCy < minCy ? minCy : (size.height * 0.38).clamp(minCy, maxCy);
  return Rect.fromCenter(
    center: Offset(size.width / 2, cy),
    width: side,
    height: side,
  );
}

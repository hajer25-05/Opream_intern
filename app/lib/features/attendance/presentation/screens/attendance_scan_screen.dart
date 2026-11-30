import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../di/attendance_di.dart';
import '../../domain/entities/check_in.dart';
import '../../domain/entities/qr_payload.dart';
import '../providers/student_attendance_providers.dart';
import '../widgets/scan_bottom_panel.dart';
import '../widgets/scan_instruction.dart';
import '../widgets/scan_overlays.dart';
import '../widgets/scan_result_sheet.dart';
import '../widgets/scan_top_bar.dart';
import '../widgets/student_attendance_common.dart';

/// Builds the camera layer. [onCode] must be called with a scanned raw value.
typedef AttendanceScannerBuilder =
    Widget Function(BuildContext context, void Function(String raw) onCode);

/// Full-screen QR scanner: scan the mentor's rotating code, read GPS and
/// `POST /api/attendance/check-in`.
class AttendanceScanScreen extends ConsumerStatefulWidget {
  const AttendanceScanScreen({super.key, this.sessionId, this.scannerBuilder});

  /// Session being checked into (from the route). If null, it is read from
  /// the QR payload (`{"sessionId": ..., "token": ...}`).
  final String? sessionId;

  /// Replaces the live camera (golden tests / devices without a camera).
  final AttendanceScannerBuilder? scannerBuilder;

  @override
  ConsumerState<AttendanceScanScreen> createState() =>
      _AttendanceScanScreenState();
}

class _AttendanceScanScreenState extends ConsumerState<AttendanceScanScreen> {
  MobileScannerController? _controller;
  bool _handling = false;
  String? _step;

  @override
  void initState() {
    super.initState();
    if (widget.scannerBuilder == null) {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- scanning

  void _onDetect(BarcodeCapture capture) {
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        _onCode(raw);
        return;
      }
    }
  }

  void _onCode(String raw) {
    if (_handling) return;
    _handling = true;
    unawaited(_pauseCamera());
    _process(raw);
  }

  Future<void> _pauseCamera() async {
    try {
      await _controller?.pause();
    } catch (_) {}
  }

  Future<void> _resume() async {
    if (!mounted) return;
    setState(() {
      _step = null;
      _handling = false;
    });
    try {
      await _controller?.start();
    } catch (_) {}
  }

  Future<void> _enterManually() async {
    if (_handling) return;
    final code = await promptText(
      context,
      title: 'Enter check-in code',
      hint: 'Ask your mentor for the check-in code',
      confirm: 'Check in',
      maxLines: 1,
    );
    if (code == null || code.isEmpty || !mounted) return;
    _onCode(code);
  }

  // ------------------------------------------------------------- check-in

  Future<bool> _isOnlineSession(String sessionId) async {
    try {
      final p = await ref
          .read(studentActivePlacementProvider.future)
          .timeout(const Duration(seconds: 5));
      if (p == null) return false;
      final list = await ref
          .read(studentTodaySessionsProvider(p.id).future)
          .timeout(const Duration(seconds: 5));
      for (final s in list) {
        if (s.id == sessionId) return sessionIsOnline(s);
      }
    } catch (_) {}
    return false;
  }

  Future<void> _process(String raw) async {
    final payload = QrPayload.parse(raw);
    final sessionId = widget.sessionId ?? payload.sessionId;
    if (sessionId == null || sessionId.isEmpty || payload.token.isEmpty) {
      await _showResult(
        ScanResultSheet.error(
          title: 'Not a check-in code',
          message:
              "This QR code isn't an Opream check-in code. Scan the code shown by your mentor.",
          primary: 'Scan again',
        ),
      );
      return _resume();
    }

    setState(() => _step = 'Getting your location…');
    final online = await _isOnlineSession(sessionId);
    Position? pos;
    while (mounted) {
      final loc = await acquireLocation();
      if (loc.position != null) {
        pos = loc.position;
        break;
      }
      if (!mounted) return;
      setState(() => _step = null);
      final choice = await _askLocation(loc.issue!, online);
      if (!mounted) return;
      if (choice == ScanLocChoice.withoutGps) break;
      if (choice != ScanLocChoice.retry) return _resume();
      setState(() => _step = 'Getting your location…');
    }
    if (!mounted) return;

    final request = CheckInRequest(
      sessionId: sessionId,
      qrToken: payload.token,
      isMockLocation: pos?.isMocked ?? false,
      deviceId: deviceIdFor(ref),
      latitude: pos?.latitude,
      longitude: pos?.longitude,
      accuracy: pos?.accuracy,
    );
    await _submit(request);
  }

  Future<void> _submit(CheckInRequest request) async {
    setState(() => _step = 'Checking you in…');
    try {
      final result = await ref.read(checkInProvider)(request);
      if (!mounted) return;
      final at = result.checkInAt ?? DateTime.now();
      final late = result.isLate;
      setState(() => _step = null);
      await _showResult(
        ScanResultSheet.success(time: Fmt.timeShort(at), late: late),
      );
      _leave();
    } catch (e) {
      if (!mounted) return;
      setState(() => _step = null);
      final err = toAppException(e);
      final kind = classifyCheckInError(err);
      final action = await _showResult(
        ScanResultSheet.forError(kind, err.message),
      );
      if (!mounted) return;
      switch (action ?? ScanErrAction.rescan) {
        case ScanErrAction.rescan:
          return _resume();
        case ScanErrAction.retrySubmit:
          return _submit(request);
        case ScanErrAction.leave:
          return _leave();
      }
    }
  }

  void _leave() {
    if (!mounted) return;
    invalidateStudentAttendance(ref);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.studentAttendance);
    }
  }

  Future<ScanErrAction?> _showResult(ScanResultSheet sheet) =>
      showScanResultSheet(context, sheet);

  Future<ScanLocChoice> _askLocation(LocationIssue issue, bool online) =>
      showScanLocationSheet(context, issue: issue, online: online);

  // ------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, c) {
          final window = scanWindowFor(
            c.biggest,
            MediaQuery.paddingOf(context),
          );
          return Stack(
            children: [
              Positioned.fill(child: _camera(window)),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: AttScanWindowPainter(window)),
                ),
              ),
              if (_step != null)
                Positioned.fromRect(
                  rect: window,
                  child: ScanBusy(text: _step!),
                ),
              Positioned(
                left: 16,
                right: 16,
                top: window.bottom + 24,
                child: const ScanInstruction(),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: SafeArea(
                  bottom: false,
                  child: ScanTopBar(controller: _controller),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ScanBottomPanel(
                  onEnterManually: _step == null ? _enterManually : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _camera(Rect window) {
    final builder = widget.scannerBuilder;
    if (builder != null) return builder(context, _onCode);
    return MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      scanWindow: window,
      errorBuilder: (context, error) => ScanCameraError(
        error: error,
        onRetry: () async {
          try {
            await _controller?.stop();
            await _controller?.start();
          } catch (_) {}
        },
        onManual: _enterManually,
      ),
    );
  }
}

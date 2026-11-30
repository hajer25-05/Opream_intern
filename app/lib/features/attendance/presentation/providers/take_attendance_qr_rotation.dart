// QR rotation for the mentor "take attendance" screen: 1 s ticker (rotation +
// backoff retry, no rebuild), 10 s roster poller, auto-retry with backoff
// (3, 6, 12, 24, 30 s…) after transient QR failures.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/session_qr_code.dart';
import '../widgets/take_attendance_qr_token.dart';
import 'take_attendance_providers.dart';

mixin TakeAttendanceQrRotation<W extends ConsumerStatefulWidget>
    on ConsumerState<W> {
  String get sessionId;

  /// True while the QR tab is the visible one.
  bool get isQrTabActive;

  Timer? _ticker; // 1 s: rotation + auto-retry checks (no rebuild)
  Timer? _poller; // 10 s: roster counter
  SessionQrCode? qrCode;
  TakeAttendanceQrToken? token;
  DateTime? _lastQrRequest;

  int _qrFailures = 0;
  DateTime? qrRetryAt;
  bool _expiredShown = false;

  DateTime clockNow() => ref.read(takeAttendanceClockProvider)();

  void onQrState(
    AsyncValue<SessionQrCode>? prev,
    AsyncValue<SessionQrCode> next,
  ) {
    if (next.isLoading) return;
    if (next.hasError) {
      final err = toAppException(next.error!);
      if (_isTransient(err)) {
        _qrFailures++;
        final secs = math.min(30, 3 * (1 << math.min(_qrFailures - 1, 4)));
        qrRetryAt = clockNow().add(Duration(seconds: secs));
      } else {
        // 403 / 409 / 422 etc. need a person: manual retry only.
        qrRetryAt = null;
      }
    } else {
      _qrFailures = 0;
      qrRetryAt = null;
    }
  }

  /// Network, offline, timeouts and 5xx are retried automatically.
  static bool _isTransient(AppException e) {
    final s = e.statusCode;
    if (e.isNetwork || e.code == 'OFFLINE') return true;
    if (s == null) return e.code != 'CANCELLED';
    return s >= 500 || s == 408 || s == 429;
  }

  void startTimers() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _poller ??= Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted && isQrTabActive)
        ref.invalidate(takeAttendanceRosterProvider(sessionId));
    });
  }

  void stopTimers() {
    _ticker?.cancel();
    _poller?.cancel();
    _ticker = null;
    _poller = null;
  }

  /// Rotation and retry checks only — the countdown repaints itself
  /// ([TakeAttendanceQrCountdown]), so the screen isn't rebuilt every second.
  void _tick() {
    if (!mounted) return;
    final state = ref.read(takeAttendanceQrProvider(sessionId));
    if (state.isLoading) return;
    final now = clockNow();
    // Rebuild once when the shown code expires (swaps in the error panel).
    final t0 = token;
    final expired = t0 == null || !t0.rotateAt.isAfter(now);
    if (expired != _expiredShown) setState(() => _expiredShown = expired);
    if (state.hasError) {
      final at = qrRetryAt;
      if (at != null && !now.isBefore(at)) {
        qrRetryAt = null;
        _lastQrRequest = now;
        ref.invalidate(takeAttendanceQrProvider(sessionId));
      }
      return;
    }
    final t = token;
    if (t != null && t.rotateAt.difference(now) <= const Duration(seconds: 2)) {
      refreshQr(auto: true);
    }
  }

  void refreshIfExpired() {
    final t = token;
    if (t == null || !t.rotateAt.isAfter(clockNow())) refreshQr(auto: true);
  }

  void refreshQr({bool auto = false}) {
    final state = ref.read(takeAttendanceQrProvider(sessionId));
    if (state.isLoading) return;
    final now = clockNow();
    if (auto) {
      // After a failure, retries go through the backoff in [_tick].
      if (state.hasError) return;
      final last = _lastQrRequest;
      if (last != null && now.difference(last) < const Duration(seconds: 5))
        return;
    }
    if (!auto) _qrFailures = 0; // a manual retry restarts the backoff
    qrRetryAt = null;
    _lastQrRequest = now;
    ref.invalidate(takeAttendanceQrProvider(sessionId));
  }
}

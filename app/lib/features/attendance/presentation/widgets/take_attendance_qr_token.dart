import 'dart:convert';

import '../../domain/entities/session_qr_code.dart';

/// The QR code currently shown, with its rotation schedule.
class TakeAttendanceQrToken {
  TakeAttendanceQrToken({
    required this.payload,
    required this.rotateAt,
    required this.period,
    required this.isImage,
    required this.periodKnown,
  });

  final String payload;
  final DateTime rotateAt;

  /// Full lifetime of one code (drives the countdown ring).
  final Duration period;
  final bool isImage;

  /// True when [period] is a real rotation interval (server TTL or our own
  /// 30 s default), false when it was only derived from `expiresAt`.
  final bool periodKnown;

  static const defaultPeriod = Duration(seconds: 30);
  static const _minPeriod = Duration(seconds: 5);
  static const _maxPeriod = Duration(hours: 1);

  static Duration _clamp(Duration d) =>
      d < _minPeriod ? _minPeriod : (d > _maxPeriod ? _maxPeriod : d);

  static TakeAttendanceQrToken? parse(
    SessionQrCode qr,
    String sessionId,
    DateTime now,
  ) {
    final token = qr.token;
    final explicit = qr.payload;
    if (token == null && explicit == null) return null;
    final isImage = (explicit ?? token!).startsWith('data:image');
    final payload =
        explicit ??
        (isImage
            ? token!
            : jsonEncode({'sessionId': sessionId, 'token': token}));

    final ttl = qr.ttl == null ? null : _clamp(qr.ttl!);
    Duration? toExpiry = qr.expiresAt?.difference(now);
    // Ignore absurd values (device clock skew) and fall back to the TTL.
    if (toExpiry != null &&
        (toExpiry < const Duration(seconds: 3) || toExpiry > _maxPeriod)) {
      toExpiry = null;
    }
    final period = ttl ?? toExpiry ?? defaultPeriod;
    var untilRotate = period;
    if (toExpiry != null && toExpiry < untilRotate) untilRotate = toExpiry;
    return TakeAttendanceQrToken(
      payload: payload,
      rotateAt: now.add(untilRotate),
      period: period,
      isImage: isImage,
      periodKnown: ttl != null || toExpiry == null,
    );
  }
}

// ---------------------------------------------------------------------------
// Tokens (shared visual language of the mentor screens).

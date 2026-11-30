/// A session's short-lived check-in code (`GET /api/sessions/:id/qr`).
class SessionQrCode {
  const SessionQrCode({this.token, this.payload, this.ttl, this.expiresAt});

  /// The signed check-in token (or a `data:image` QR rendered by the server).
  final String? token;

  /// A ready-made QR payload, when the server sends one.
  final String? payload;

  /// How long one code lives (rotation interval), when the server says.
  final Duration? ttl;

  /// When this code expires, when the server says.
  final DateTime? expiresAt;

  bool get isEmpty => token == null && payload == null;
}

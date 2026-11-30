import 'dart:convert';

/// A scanned check-in code: the token and, when the QR carries it, the
/// session id.
class QrPayload {
  const QrPayload({required this.token, this.sessionId});

  final String token;
  final String? sessionId;

  /// Accepts a raw token, JSON (`{sessionId, token|qrToken}`) or a URL with
  /// `?sessionId=&token=` query parameters.
  factory QrPayload.parse(String raw) {
    final text = raw.trim();
    if (text.startsWith('{')) {
      try {
        final j = jsonDecode(text);
        if (j is Map) {
          final token = _str(j, ['token', 'qrToken', 'qr_token', 't']);
          if (token != null) {
            return QrPayload(
              token: token,
              sessionId: _str(j, ['sessionId', 'session_id', 'sid', 's']),
            );
          }
        }
      } catch (_) {}
    }
    final uri = Uri.tryParse(text);
    if (uri != null && uri.hasScheme && uri.queryParameters.isNotEmpty) {
      final q = uri.queryParameters;
      final token = q['token'] ?? q['qrToken'] ?? q['qr_token'] ?? q['t'];
      if (token != null && token.isNotEmpty) {
        return QrPayload(
          token: token,
          sessionId: q['sessionId'] ?? q['session_id'] ?? q['sid'],
        );
      }
    }
    return QrPayload(token: text);
  }

  /// The first non-null value under [keys] as text (numbers / booleans
  /// stringified, objects by their name / title / label); null when that
  /// value is empty.
  static String? _str(Map m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v == null) continue;
      var s = '';
      if (v is String) {
        s = v;
      } else if (v is num || v is bool) {
        s = v.toString();
      } else if (v is Map) {
        for (final ik in const ['name', 'title', 'label', 'fullName']) {
          final inner = v[ik];
          if (inner != null) {
            s = inner.toString();
            break;
          }
        }
      }
      return s.isEmpty ? null : s;
    }
    return null;
  }
}

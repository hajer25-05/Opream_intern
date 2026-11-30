import 'dart:convert';

/// What the client can tell about the activation / reset token before the
/// server sees it.
enum ActivationTokenStatus { missing, invalid, expired, ok }

/// Best-effort, unverified read of a JWT payload (base64url). Opaque
/// (non-JWT) tokens are accepted as-is and judged by the server.
class ActivationTokenInfo {
  const ActivationTokenInfo(this.status, {this.email, this.role});

  final ActivationTokenStatus status;
  final String? email;
  final String? role;

  factory ActivationTokenInfo.parse(String? token) {
    final t = token?.trim() ?? '';
    if (t.isEmpty) {
      return const ActivationTokenInfo(ActivationTokenStatus.missing);
    }
    final parts = t.split('.');
    if (parts.length != 3) {
      // Not a JWT — nothing to decode; the server decides.
      return const ActivationTokenInfo(ActivationTokenStatus.ok);
    }
    try {
      final raw = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final payload = jsonDecode(raw);
      if (payload is! Map) {
        return const ActivationTokenInfo(ActivationTokenStatus.invalid);
      }
      String? email;
      for (final k in [
        'email',
        'account',
        'academicEmail',
        'sub',
        'username',
      ]) {
        final v = payload[k];
        if (v is String && v.contains('@')) {
          email = v.trim();
          break;
        }
      }
      final role = payload['role'] is String
          ? (payload['role'] as String).toLowerCase()
          : null;
      final exp = payload['exp'];
      if (exp is num) {
        final expiry = DateTime.fromMillisecondsSinceEpoch(
          (exp * 1000).toInt(),
        );
        if (expiry.isBefore(DateTime.now())) {
          return ActivationTokenInfo(
            ActivationTokenStatus.expired,
            email: email,
            role: role,
          );
        }
      }
      return ActivationTokenInfo(
        ActivationTokenStatus.ok,
        email: email,
        role: role,
      );
    } catch (_) {
      return const ActivationTokenInfo(ActivationTokenStatus.invalid);
    }
  }
}

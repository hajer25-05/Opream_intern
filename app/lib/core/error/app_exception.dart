/// A user-presentable failure (NFR-U4: no raw technical errors shown).
///
/// Pure Dart: the domain and presentation layers depend on this type only.
/// The data layer throws `ApiException` (core/network), which is an
/// [AppException].
///
/// The backend's error body is `{error: {code, message, details?}}` where
/// `details` is `{missing: [...]}` for `MISSING_FIELDS` or `{errors: [...]}`
/// for `VALIDATION_ERROR`.
class AppException implements Exception {
  AppException(this.message, {this.statusCode, this.code, this.details});

  final String message;
  final int? statusCode;
  final String? code;

  /// Raw `error.details` object from the server, when present.
  final Map<String, dynamic>? details;

  bool get isUnauthorized => statusCode == 401;

  bool get isForbidden => statusCode == 403 || code == 'ROLE_FORBIDDEN';

  bool get isNetwork => code == 'NETWORK';

  bool get isOffline => code == 'OFFLINE';

  /// `details.missing` (MISSING_FIELDS).
  List<String> get missingFields => stringList(details?['missing']);

  /// `details.errors` (VALIDATION_ERROR).
  List<String> get fieldErrors => stringList(details?['errors']);

  @override
  String toString() => message;

  static const genericMessage = 'Something went wrong. Please try again.';

  /// Maps any thrown object to an [AppException] for display. Errors from the
  /// data layer already are [AppException]s; anything else becomes a generic
  /// message.
  static AppException from(Object error) =>
      error is AppException ? error : AppException(genericMessage);

  /// Normalises a `details.missing` / `details.errors` list to strings.
  static List<String> stringList(dynamic v) {
    if (v is List) {
      return v
          .map((e) {
            if (e is String) return e;
            if (e is Map) {
              final m = e['message'] ?? e['msg'] ?? e['field'] ?? e['path'];
              return m?.toString() ?? '';
            }
            return e?.toString() ?? '';
          })
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }
    return const [];
  }
}

/// Pure mapping used by presentation helpers (snackbars, error states).
AppException toAppException(Object error) => AppException.from(error);

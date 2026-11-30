import 'package:dio/dio.dart';

import '../error/app_exception.dart';

/// The data layer's error: an [AppException] built from Dio failures and the
/// backend's error body (NFR-U4: no raw technical errors shown).
///
/// The backend's error body is `{error: {code, message, details?}}` where
/// `details` is `{missing: [...]}` for `MISSING_FIELDS` or `{errors: [...]}`
/// for `VALIDATION_ERROR`. [message] already includes those field hints when
/// the server's own message does not.
class ApiException extends AppException {
  ApiException(super.message, {super.statusCode, super.code, super.details});

  static const offlineMessage =
      'Server is unreachable. Please try again later.';

  static ApiException from(Object error) {
    if (error is ApiException) return error;
    if (error is AppException) {
      return ApiException(
        error.message,
        statusCode: error.statusCode,
        code: error.code,
        details: error.details,
      );
    }
    if (error is DioException) {
      final inner = error.error;
      if (inner is ApiException) return inner;
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return ApiException('No internet connection.', code: 'NETWORK');
        case DioExceptionType.cancel:
          return ApiException('Request cancelled.', code: 'CANCELLED');
        default:
          break;
      }
      final res = error.response;
      return fromResponse(res?.statusCode, res?.data);
    }
    return ApiException(AppException.genericMessage);
  }

  /// Maps an error response (status + decoded body) to an [ApiException].
  static ApiException fromResponse(int? status, dynamic data) {
    // ngrok "endpoint offline" pages (ERR_NGROK_3200 …) are HTML.
    if (data is String && isNgrokOfflinePage(data)) {
      return ApiException(offlineMessage, statusCode: status, code: 'OFFLINE');
    }
    final details = _detailsFrom(data);
    final code = _codeFrom(data);
    final serverMsg = _messageFrom(data);
    final message = _withDetails(serverMsg ?? _defaultFor(status), details);
    return ApiException(
      message,
      statusCode: status,
      code: code,
      details: details,
    );
  }

  static bool isNgrokOfflinePage(String body) {
    final s = body.toLowerCase();
    return s.contains('err_ngrok') || s.contains('ngrok');
  }

  static String _defaultFor(int? status) {
    switch (status) {
      case 400:
      case 422:
        return 'Please check the entered data.';
      case 401:
        return 'Your session has expired. Please log in again.';
      case 403:
        return "You don't have permission to do this.";
      case 404:
        return 'Not found.';
      case 409:
        return 'This action conflicts with the current state.';
      case 423:
        return 'Account locked. Try again in 15 minutes.';
      case 429:
        return 'Too many attempts. Please wait a moment.';
      default:
        return 'Server error.';
    }
  }

  /// Appends `details.missing` / `details.errors` when the message does not
  /// already mention them (e.g. "Invalid student data" + "universityId is required").
  static String _withDetails(String message, Map<String, dynamic>? details) {
    if (details == null) return message;
    final missing = _stringList(details['missing']);
    final errors = _stringList(details['errors']);
    var out = message;
    if (missing.isNotEmpty && !missing.every(out.contains)) {
      out = '${_trimDot(out)}. Missing: ${missing.join(', ')}.';
    }
    if (errors.isNotEmpty && !errors.every(out.contains)) {
      out = '${_trimDot(out)}: ${errors.join('; ')}.';
    }
    return out;
  }

  static String _trimDot(String s) =>
      s.endsWith('.') ? s.substring(0, s.length - 1) : s;

  static List<String> _stringList(dynamic v) => AppException.stringList(v);

  static Map<String, dynamic>? _detailsFrom(dynamic data) {
    if (data is! Map) return null;
    final err = data['error'];
    final d = (err is Map ? err['details'] : null) ?? data['details'];
    if (d is Map) return d.map((k, v) => MapEntry(k.toString(), v));
    if (d is List) return {'errors': d};
    // Some validators put `errors` at the top level.
    final top = data['errors'] ?? (err is Map ? err['errors'] : null);
    if (top is List && top.isNotEmpty) return {'errors': top};
    return null;
  }

  static String? _messageFrom(dynamic data) {
    if (data is Map) {
      for (final k in ['message', 'error', 'detail', 'msg']) {
        final v = data[k];
        if (v is String && v.trim().isNotEmpty) return v;
        if (v is Map) {
          final m = _messageFrom(v);
          if (m != null) return m;
        }
      }
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is String) return first;
        if (first is Map) return _messageFrom(first);
      }
    }
    return null;
  }

  static String? _codeFrom(dynamic data) {
    if (data is Map) {
      final err = data['error'];
      final v = (err is Map ? err['code'] : null) ?? data['code'];
      if (v != null) return v.toString();
    }
    return null;
  }
}

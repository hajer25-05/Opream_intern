// Defensive JSON helpers.
//
// The backend's response shapes are not formally documented, so every model
// reads fields through these helpers, which accept several candidate keys
// (camelCase / snake_case / nested) and never throw on a missing or mistyped
// value.

typedef Json = Map<String, dynamic>;

class J {
  J._();

  /// Unwraps common envelopes: `{data: ...}`, `{result: ...}`, `{success, data}`.
  static dynamic unwrap(dynamic body) {
    var cur = body;
    for (var i = 0; i < 3; i++) {
      if (cur is Map && cur.length <= 6) {
        if (cur.containsKey('data') && cur['data'] != null) {
          cur = cur['data'];
          continue;
        }
        if (cur.containsKey('result') && cur['result'] != null) {
          cur = cur['result'];
          continue;
        }
      }
      break;
    }
    return cur;
  }

  /// Extracts a list from a response that may be a bare list or an object
  /// containing the list under one of [keys] (or a common default key).
  static List<Json> list(dynamic body, [List<String> keys = const []]) {
    var cur = unwrap(body);
    if (cur is List) return cur.whereType<Map>().map(asJson).toList();
    if (cur is Map) {
      for (final k in [
        ...keys,
        'items',
        'results',
        'rows',
        'docs',
        'records',
        'list',
      ]) {
        final v = cur[k];
        if (v is List) return v.whereType<Map>().map(asJson).toList();
      }
      // Fallback: the first list value in the object.
      for (final v in cur.values) {
        if (v is List && (v.isEmpty || v.first is Map)) {
          return v.whereType<Map>().map(asJson).toList();
        }
      }
    }
    return const [];
  }

  /// Extracts a single object (optionally under one of [keys]).
  static Json obj(dynamic body, [List<String> keys = const []]) {
    final cur = unwrap(body);
    if (cur is Map) {
      for (final k in keys) {
        final v = cur[k];
        if (v is Map) return asJson(v);
      }
      return asJson(cur);
    }
    return <String, dynamic>{};
  }

  static Json asJson(Map m) => m.map((k, v) => MapEntry(k.toString(), v));

  /// Reads a value by trying each key in order. Keys may be dotted paths
  /// (`'student.user.firstName'`).
  static dynamic pick(Json? m, List<String> keys) {
    if (m == null) return null;
    for (final k in keys) {
      dynamic cur = m;
      for (final part in k.split('.')) {
        if (cur is Map && cur.containsKey(part)) {
          cur = cur[part];
        } else {
          cur = null;
          break;
        }
      }
      if (cur != null) return cur;
    }
    return null;
  }

  static String str(Json? m, List<String> keys, [String fallback = '']) {
    final v = pick(m, keys);
    if (v == null) return fallback;
    if (v is String) return v;
    if (v is num || v is bool) return v.toString();
    if (v is Map) {
      // e.g. {name: 'Tech Solutions'} or {title: ...}
      final inner = pick(asJson(v), ['name', 'title', 'label', 'fullName']);
      if (inner != null) return inner.toString();
    }
    return fallback;
  }

  static String? strOrNull(Json? m, List<String> keys) {
    final s = str(m, keys);
    return s.isEmpty ? null : s;
  }

  /// The record's own id. `id`/`_id` win over the [extra] aliases, so a
  /// record that also carries foreign keys never reports one of those.
  static String id(Json? m, [List<String> extra = const []]) =>
      ref(m, ['id', '_id', ...extra, 'uuid']) ?? '';

  /// Reads a reference (foreign key) that the API may send either as a bare id
  /// string (`"studentId": "6b0c…"`) or as a populated object
  /// (`"studentId": {"id": "6b0c…", "firstName": …}`). Returns the id, never
  /// the object's name.
  static String? ref(Json? m, List<String> keys) {
    if (m == null) return null;
    for (final k in keys) {
      final v = pick(m, [k]);
      if (v == null) continue;
      if (v is String) {
        if (v.isNotEmpty) return v;
        continue;
      }
      if (v is num) return v.toString();
      if (v is Map) {
        final inner = pick(asJson(v), ['id', '_id']);
        if (inner is String && inner.isNotEmpty) return inner;
        if (inner is num) return inner.toString();
      }
    }
    return null;
  }

  /// True for a 24-hex Mongo ObjectId — used to avoid showing a bare id where
  /// a display name is expected (e.g. `company: "6b0b…"`).
  static bool looksLikeId(String s) => RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s);

  /// Like [str] but skips values that are bare ids (see [looksLikeId]).
  static String name(Json? m, List<String> keys, [String fallback = '']) {
    for (final k in keys) {
      final s = str(m, [k]);
      if (s.isNotEmpty && !looksLikeId(s)) return s;
    }
    return fallback;
  }

  /// `total` from a paginated envelope `{page, limit, total, items}`, or null
  /// when the body is not an envelope.
  static int? total(dynamic body) {
    final cur = unwrap(body);
    if (cur is Map) {
      final v = cur['total'];
      if (v is num) return v.toInt();
    }
    return null;
  }

  static int integer(Json? m, List<String> keys, [int fallback = 0]) {
    final v = pick(m, keys);
    if (v is int) return v;
    if (v is num) return v.round();
    if (v is String)
      return int.tryParse(v) ?? double.tryParse(v)?.round() ?? fallback;
    return fallback;
  }

  static double number(Json? m, List<String> keys, [double fallback = 0]) {
    final v = pick(m, keys);
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }

  static double? numberOrNull(Json? m, List<String> keys) {
    final v = pick(m, keys);
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static bool boolean(Json? m, List<String> keys, [bool fallback = false]) {
    final v = pick(m, keys);
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v == 'true' || v == '1' || v.toLowerCase() == 'yes';
    return fallback;
  }

  static DateTime? date(Json? m, List<String> keys) {
    final v = pick(m, keys);
    if (v is String) return DateTime.tryParse(v)?.toLocal();
    if (v is int) {
      // seconds vs milliseconds
      return DateTime.fromMillisecondsSinceEpoch(
        v < 100000000000 ? v * 1000 : v,
      ).toLocal();
    }
    return null;
  }

  static Json? child(Json? m, List<String> keys) {
    final v = pick(m, keys);
    return v is Map ? asJson(v) : null;
  }

  static List<Json> children(Json? m, List<String> keys) {
    final v = pick(m, keys);
    if (v is List) return v.whereType<Map>().map(asJson).toList();
    return const [];
  }

  static List<String> strings(Json? m, List<String> keys) {
    final v = pick(m, keys);
    if (v is List) {
      return v
          .map(
            (e) => e is Map
                ? str(asJson(e), ['name', 'title', 'label'])
                : e.toString(),
          )
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (v is String && v.isNotEmpty) {
      return v
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return const [];
  }
}

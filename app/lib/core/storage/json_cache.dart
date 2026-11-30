import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Tiny offline cache for GET responses (NFR-O1: schedule, tasks and
/// materials metadata viewable offline). Stores raw decoded JSON.
class JsonCache {
  JsonCache._(this._prefs);

  final SharedPreferences? _prefs;

  static Future<JsonCache> create() async {
    try {
      return JsonCache._(await SharedPreferences.getInstance());
    } catch (_) {
      return JsonCache._(null);
    }
  }

  static const _prefix = 'opream.cache.';

  dynamic read(String key) {
    final s = _prefs?.getString('$_prefix$key');
    if (s == null) return null;
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, dynamic value) async {
    try {
      await _prefs?.setString('$_prefix$key', jsonEncode(value));
    } catch (_) {}
  }

  Future<void> clear() async {
    final p = _prefs;
    if (p == null) return;
    for (final k in p.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await p.remove(k);
    }
  }

  // Small key/value helpers for local-only features (bookmarks, notes).
  List<String> readStrings(String key) =>
      _prefs?.getStringList('opream.local.$key') ?? const [];

  Future<void> writeStrings(String key, List<String> v) async {
    try {
      await _prefs?.setStringList('opream.local.$key', v);
    } catch (_) {}
  }

  String? readString(String key) => _prefs?.getString('opream.local.$key');

  Future<void> writeString(String key, String v) async {
    try {
      await _prefs?.setString('opream.local.$key', v);
    } catch (_) {}
  }
}

import 'dart:math';

import '../../../../core/storage/json_cache.dart';

/// On-device attendance state: the install's device id and the sessions the
/// student sent an excuse for.
class AttendanceLocalDataSource {
  AttendanceLocalDataSource(this._cache);

  final JsonCache _cache;

  static const _deviceIdKey = 'deviceId';
  static const _excusesKey = 'attendanceExcuses';

  /// A random 128-bit hex id generated once and persisted locally.
  String deviceId() {
    final existing = _cache.readString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final rnd = Random.secure();
    final id = List.generate(
      16,
      (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    _cache.writeString(_deviceIdKey, id);
    return id;
  }

  Set<String> submittedExcuses() => _cache.readStrings(_excusesKey).toSet();

  Future<void> writeSubmittedExcuses(Set<String> sessionIds) =>
      _cache.writeStrings(_excusesKey, sessionIds.toList());
}

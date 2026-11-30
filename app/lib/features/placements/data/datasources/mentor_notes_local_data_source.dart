import 'dart:convert';

import '../../../../core/storage/json_cache.dart';
import '../../domain/entities/mentor_note.dart';

/// Private mentor notes per placement, stored on-device as
/// `{placementId: {text, at}}`.
class MentorNotesLocalDataSource {
  MentorNotesLocalDataSource(this._cache);

  final JsonCache _cache;

  static const _key = 'mentorNotes';

  Map<String, MentorNote> read() {
    final raw = _cache.readString(_key);
    if (raw == null) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return m.map(
        (k, v) => MapEntry(
          k,
          MentorNote(
            v['text'] as String? ?? '',
            DateTime.tryParse(v['at'] as String? ?? '') ?? DateTime.now(),
          ),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> write(Map<String, MentorNote> notes) => _cache.writeString(
    _key,
    jsonEncode(
      notes.map(
        (k, v) =>
            MapEntry(k, {'text': v.text, 'at': v.updatedAt.toIso8601String()}),
      ),
    ),
  );
}

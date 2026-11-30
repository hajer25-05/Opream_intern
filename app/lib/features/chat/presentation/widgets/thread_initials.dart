/// Up to two initials from a subject/title, using only letters and digits and
/// ignoring bracketed tags: '[APP-TEST] Mentor to college check-in' -> 'MT'.
/// Shared by the chat screen and the profile message list.
String initialsOf(String text) {
  final letter = RegExp(r'[A-Za-z0-9؀-ۿ]');
  String pick(String source) {
    final out = StringBuffer();
    for (final w in source.trim().split(RegExp(r'\s+'))) {
      final m = letter.firstMatch(w);
      if (m == null) continue;
      out.write(m.group(0));
      if (out.length == 2) break;
    }
    return out.toString().toUpperCase();
  }

  final untagged = pick(text.replaceAll(RegExp(r'\[[^\]]*\]'), ' '));
  final result = untagged.isNotEmpty ? untagged : pick(text);
  return result.isEmpty ? '?' : result;
}

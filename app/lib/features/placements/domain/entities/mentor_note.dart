/// A private mentor note about one placement. Stored on-device only — the
/// API has no mentor-notes endpoint.
class MentorNote {
  MentorNote(this.text, this.updatedAt);

  final String text;
  final DateTime updatedAt;
}

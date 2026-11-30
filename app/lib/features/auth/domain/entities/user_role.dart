enum UserRole {
  student,
  mentor,
  unsupported;

  /// Maps a backend role name ("Student", "intern", "Mentor", "supervisor"…).
  static UserRole parse(String r) {
    final s = r.toLowerCase();
    if (s.contains('student') || s.contains('intern')) return UserRole.student;
    if (s.contains('mentor') || s.contains('supervisor')) {
      return UserRole.mentor;
    }
    return UserRole.unsupported;
  }
}

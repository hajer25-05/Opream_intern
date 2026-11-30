import 'user_role.dart';

export 'user_role.dart';

class AppUser {
  AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.rawRole,
    this.avatarUrl,
    this.department,
    this.level,
    this.universityId,
    this.studentId,
    this.mentorId,
    this.companyName,
    this.companyId,
    this.title,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final UserRole role;
  final String rawRole;
  final String? avatarUrl;
  final String? department;
  final String? level;
  final String? universityId;

  /// Domain profile ids (Student / Mentor documents), when the API exposes them.
  final String? studentId;
  final String? mentorId;
  final String? companyName;

  /// Company the user belongs to (mentors / company admins); null for college users.
  final String? companyId;

  /// Honorific / job title for mentors ("Dr.").
  final String? title;

  String get fullName {
    final n = '$firstName $lastName'.trim();
    return n.isEmpty ? email : n;
  }

  /// Name shown in greetings: "Sama" for students, "Dr.Ahmed" style for mentors.
  String get greetingName {
    if (firstName.isEmpty) return fullName;
    if (role == UserRole.mentor && (title ?? '').isNotEmpty) {
      return '$title$firstName';
    }
    return firstName;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  static UserRole parseRole(String r) => UserRole.parse(r);
}

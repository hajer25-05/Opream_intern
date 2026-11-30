import '../../../../core/network/json.dart';
import '../../domain/entities/app_user.dart';

/// Maps `/api/auth/me` (or the login payload's user) to an [AppUser].
AppUser appUserFromJson(Json json) {
  // /api/auth/me may return {user, permissions} or the user directly.
  final u = J.child(json, ['user']) ?? json;
  var roleStr = J.str(u, ['role', 'roleName', 'type', 'userType', 'role.name']);
  if (roleStr.isEmpty) {
    final roles = J.strings(u, ['roles']);
    if (roles.isNotEmpty) roleStr = roles.first;
  }
  final profile = J.child(u, ['student', 'mentor', 'profile']) ?? const {};
  var first = J.str(u, ['firstName', 'first_name', 'givenName']);
  var last = J.str(u, ['lastName', 'last_name', 'familyName']);
  if (first.isEmpty) {
    first = J.str(profile, ['firstName', 'first_name']);
    last = J.str(profile, ['lastName', 'last_name']);
  }
  if (first.isEmpty) {
    final full = J.str(u, ['name', 'fullName', 'full_name', 'displayName']);
    final parts = full.split(' ');
    first = parts.isNotEmpty ? parts.first : '';
    last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }
  return AppUser(
    id: J.id(u, ['userId']),
    firstName: first,
    lastName: last,
    email: J.str(u, ['email', 'academicEmail', 'account', 'username']),
    role: UserRole.parse(roleStr),
    rawRole: roleStr,
    avatarUrl: J.strOrNull(u, [
      'avatarUrl',
      'avatar',
      'photoUrl',
      'photo',
      'image',
    ]),
    department: J.strOrNull(u, [
      'department',
      'student.department',
      'profile.department',
    ]),
    level: J.strOrNull(u, ['level', 'academicLevel', 'year', 'student.level']),
    universityId: J.strOrNull(u, [
      'universityId',
      'student.universityId',
      'profile.universityId',
    ]),
    // `/api/auth/me` returns {student: "<id>"|null, mentor: "<id>"|null}.
    studentId:
        J.ref(u, ['studentId', 'student']) ??
        (u['student'] is String ? u['student'] as String : null),
    mentorId:
        J.ref(u, ['mentorId', 'mentor']) ??
        (u['mentor'] is String ? u['mentor'] as String : null),
    companyName: J.strOrNull(u, [
      'company.name',
      'companyName',
      'mentor.company.name',
    ]),
    companyId: J.ref(u, ['companyId', 'company']),
    title: J.strOrNull(u, ['title', 'honorific']),
  );
}

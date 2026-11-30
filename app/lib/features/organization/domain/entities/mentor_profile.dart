/// Mentor record. [id] is the mentor document id (= `/api/auth/me` `mentor`),
/// [userId] the login user id (= chat message sender).
class MentorProfile {
  MentorProfile({
    required this.id,
    required this.name,
    this.userId,
    this.account,
    this.branchId,
    this.tracks = const [],
    this.isActive = true,
    this.assignedStudents = 0,
  });

  final String id;
  final String name;
  final String? userId;
  final String? account;
  final String? branchId;
  final List<String> tracks;
  final bool isActive;
  final int assignedStudents;
}

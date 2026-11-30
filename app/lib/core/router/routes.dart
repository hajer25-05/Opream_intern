/// Route paths. Use these helpers instead of string literals in screens:
///   context.push(Routes.internship(id));
class Routes {
  Routes._();

  static const splash = '/';

  // Auth
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const activate = '/activate'; // ?token=
  static const resetPassword = '/reset-password'; // ?token=

  // Student (bottom-nav tabs)
  static const studentHome = '/s/home';
  static const studentExams = '/s/exams';
  static const studentInternships = '/s/internships';
  static const studentApplications = '/s/applications';
  static const studentProfile = '/s/profile';

  static String internship(String id) => '/s/internships/$id';

  static String application(String id) => '/s/applications/$id';

  static String exam(String id) => '/s/exams/$id';

  static String examTake(String id) => '/exam/$id/take';

  static String examResult(String id) => '/exam/$id/result';

  // Mentor (bottom-nav tabs)
  static const mentorHome = '/m/home';
  static const mentorStudents = '/m/students';
  static const mentorSessions = '/m/sessions';
  static const mentorTasks = '/m/tasks';
  static const mentorReports = '/m/reports';

  static String mentorStudent(String placementId) => '/m/students/$placementId';

  /// Mentor: take attendance for a session (QR + roster checklist).
  static String mentorSessionAttendance(String sessionId) =>
      '/m/sessions/$sessionId/attendance';

  // Student attendance (full screen, above the shell)
  static const studentAttendance = '/attendance';

  static String attendanceScan({String? sessionId}) =>
      '/attendance/scan${sessionId == null ? '' : '?sessionId=$sessionId'}';

  // Common (full screen, above the shells)
  static const notifications = '/notifications';

  static String chat(String threadId, {String? title}) =>
      '/chat/$threadId${title == null ? '' : '?title=${Uri.encodeComponent(title)}'}';

  static bool isAuthRoute(String location) =>
      location.startsWith(login) ||
      location.startsWith(forgotPassword) ||
      location.startsWith(activate) ||
      location.startsWith(resetPassword);
}

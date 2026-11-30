import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/attendance_local_data_source.dart';
import '../data/datasources/attendance_remote_data_source.dart';
import '../data/repositories/attendance_repository_impl.dart';
import '../domain/repositories/attendance_repository.dart';
import '../domain/usecases/check_in.dart';
import '../domain/usecases/check_out.dart';
import '../domain/usecases/decide_excuse.dart';
import '../domain/usecases/get_attendance_overview.dart';
import '../domain/usecases/get_device_id.dart';
import '../domain/usecases/get_placement_attendance.dart';
import '../domain/usecases/get_session_attendees.dart';
import '../domain/usecases/get_session_qr.dart';
import '../domain/usecases/get_session_roster.dart';
import '../domain/usecases/manual_mark.dart';
import '../domain/usecases/submit_excuse.dart';
import '../domain/usecases/submitted_excuses.dart';

final attendanceRemoteDataSourceProvider = Provider(
  (ref) => AttendanceRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final attendanceLocalDataSourceProvider = Provider(
  (ref) => AttendanceLocalDataSource(ref.watch(jsonCacheProvider)),
);

final attendanceRepositoryProvider = Provider<AttendanceRepository>(
  (ref) => AttendanceRepositoryImpl(
    ref.watch(attendanceRemoteDataSourceProvider),
    ref.watch(attendanceLocalDataSourceProvider),
  ),
);

// Mentor
final getPlacementAttendanceProvider = Provider(
  (ref) => GetPlacementAttendance(ref.watch(attendanceRepositoryProvider)),
);
final getSessionQrProvider = Provider(
  (ref) => GetSessionQr(ref.watch(attendanceRepositoryProvider)),
);
final getSessionRosterProvider = Provider(
  (ref) => GetSessionRoster(ref.watch(attendanceRepositoryProvider)),
);
final getSessionAttendeesProvider = Provider(
  (ref) => GetSessionAttendees(ref.watch(attendanceRepositoryProvider)),
);
final manualMarkProvider = Provider(
  (ref) => ManualMark(ref.watch(attendanceRepositoryProvider)),
);
final decideExcuseProvider = Provider(
  (ref) => DecideExcuse(ref.watch(attendanceRepositoryProvider)),
);

// Student
final getAttendanceOverviewProvider = Provider(
  (ref) => GetAttendanceOverview(ref.watch(attendanceRepositoryProvider)),
);
final checkInProvider = Provider(
  (ref) => CheckIn(ref.watch(attendanceRepositoryProvider)),
);
final checkOutProvider = Provider(
  (ref) => CheckOut(ref.watch(attendanceRepositoryProvider)),
);
final submitExcuseProvider = Provider(
  (ref) => SubmitExcuse(ref.watch(attendanceRepositoryProvider)),
);
final getDeviceIdProvider = Provider(
  (ref) => GetDeviceId(ref.watch(attendanceRepositoryProvider)),
);
final getSubmittedExcusesProvider = Provider(
  (ref) => GetSubmittedExcuses(ref.watch(attendanceRepositoryProvider)),
);
final saveSubmittedExcusesProvider = Provider(
  (ref) => SaveSubmittedExcuses(ref.watch(attendanceRepositoryProvider)),
);

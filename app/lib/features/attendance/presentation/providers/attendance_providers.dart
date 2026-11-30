import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/attendance_di.dart';
import '../../domain/entities/attendance_record.dart';

/// A placement's attendance records (mentor view).
final placementAttendanceProvider = FutureProvider.autoDispose
    .family<List<AttendanceRecord>, String>(
      (ref, id) => ref.watch(getPlacementAttendanceProvider)(id),
    );

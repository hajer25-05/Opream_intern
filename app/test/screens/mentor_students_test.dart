import 'package:flutter_test/flutter_test.dart';
import 'package:opream/features/placements/domain/entities/placement.dart';
import 'package:opream/features/reports/domain/entities/daily_report.dart';
import 'package:opream/features/reports/domain/entities/mentor_report_entry.dart';
import 'package:opream/features/placements/data/models/placement_models.dart';
import 'package:opream/features/placements/presentation/providers/placements_providers.dart';
import 'package:opream/features/reports/presentation/providers/reports_providers.dart';
import 'package:opream/features/placements/presentation/screens/mentor_students_screen.dart';
import 'package:opream/shared/widgets/app_shell.dart';

import '../helpers/render.dart';

Placement _p(
  String id,
  String name,
  String dept,
  String year,
  String company,
  String track,
  num attendance,
  int done, {
  String gender = 'male',
  String status = 'Active',
  String? riskReason,
}) =>
    placementFromJson({
      'id': id,
      'status': status,
      'student': {
        'id': 's$id',
        'name': name,
        'department': dept,
        'level': year,
        'gender': gender,
        'userId': 'u$id',
      },
      'company': {'name': company},
      'track': track,
      'attendanceRate': attendance,
      'stats': {'completedTasks': done, 'totalTasks': 10},
      'atRiskReason': ?riskReason,
    });

List<Placement> _designPlacements() => [
      _p('1', 'Ahmed Mohamed', 'Computer Science', '4th Year', 'Tech Solutions', 'Frontend', 75, 8),
      _p('2', 'Sara Ali', 'AI & Data Science', '3rd Year', 'Global Tech', 'Data Analyst', 50, 4, gender: 'female'),
      _p('3', 'Omar Mohamed', 'Computer Engineering', '4th Year', 'Creative Studio', 'UI/UX', 30, 2,
          riskReason: 'Missed 2 consecutive weekly logs & mentor checks'),
      _p('4', 'Nour Khaled', 'Software Engineering', '3rd Year', 'Apex Systems', 'Backend', 92, 10, gender: 'female'),
      _p('5', 'Youssef Adel', 'Computer Science', '4th Year', 'Tech Solutions', 'Backend', 95, 10),
      _p('6', 'Mariam Hany', 'Computer Science', '3rd Year', 'Global Tech', 'Frontend', 96, 10, gender: 'female'),
      _p('7', 'Karim Samir', 'Computer Engineering', '4th Year', 'Apex Systems', 'DevOps', 88, 7),
      _p('8', 'Laila Fathy', 'AI & Data Science', '4th Year', 'Global Tech', 'ML', 88, 7, gender: 'female'),
      _p('9', 'Hassan Tarek', 'Software Engineering', '4th Year', 'Creative Studio', 'UI/UX', 88, 6, status: 'Completed'),
      _p('10', 'Dina Magdy', 'Computer Science', '3rd Year', 'Tech Solutions', 'QA', 88, 6,
          gender: 'female', status: 'Completed'),
      _p('11', 'Omar Ehab', 'Computer Engineering', '3rd Year', 'Apex Systems', 'Backend', 88, 6, status: 'Completed'),
      _p('12', 'Salma Nabil', 'AI & Data Science', '3rd Year', 'Global Tech', 'Data Analyst', 88, 6,
          gender: 'female', status: 'Completed'),
    ];

void main() {
  testWidgets('mentor_students matches design', (tester) async {
    final placements = _designPlacements();
    final today = DateTime.now();
    // 10 of 12 students submitted a log this week (all but Sara and Omar Ehab).
    final reports = [
      for (final p in placements)
        if (p.id != '2' && p.id != '11')
          MentorReportEntry(
            report: DailyReport(id: 'r${p.id}', student: p.student, date: today, status: 'Approved', placementId: p.id),
            placement: p,
          ),
    ];
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorStudentsScreen(),
        name: 'mentor_students',
        height: 1236,
        navTabs: mentorTabs,
        navIndex: 1,
        overrides: [
          ...overrides,
          mentorPlacementsProvider.overrideWith((ref) async => placements),
          mentorReportEntriesProvider.overrideWith((ref) async => reports),
        ]);
  });

  testWidgets('mentor_students empty state', (tester) async {
    final overrides = await baseOverrides(user: fakeMentor());
    await renderScreen(tester, const MentorStudentsScreen(),
        name: 'mentor_students_empty',
        height: 844,
        navTabs: mentorTabs,
        navIndex: 1,
        overrides: [
          ...overrides,
          mentorPlacementsProvider.overrideWith((ref) async => <Placement>[]),
          mentorReportEntriesProvider.overrideWith((ref) async => <MentorReportEntry>[]),
        ]);
  });
}

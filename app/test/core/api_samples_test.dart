// Parses the REAL backend responses captured in ../design/api_samples and
// checks the core models read the right keys.
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/api_exception.dart';
import 'package:opream/core/network/json.dart';
import 'package:opream/features/reports/data/models/report_models.dart';
import 'package:opream/features/reports/domain/entities/daily_report.dart';
import 'package:opream/features/organization/data/models/organization_models.dart';
import 'package:opream/features/applications/data/models/application_models.dart';
import 'package:opream/features/applications/domain/entities/application.dart';
import 'package:opream/features/internships/data/models/opportunity_model.dart';
import 'package:opream/features/placements/data/models/placement_models.dart';
import 'package:opream/features/sessions/data/models/training_session_model.dart';
import 'package:opream/features/auth/data/models/app_user_model.dart';
import 'package:opream/features/auth/domain/entities/app_user.dart';
import 'package:opream/features/chat/data/models/chat_models.dart';
import 'package:opream/features/notifications/data/models/app_notification_model.dart';

const _root = '../design/api_samples';

dynamic _load(String name) => jsonDecode(File('$_root/$name').readAsStringSync());

DioException _dioError(int status, dynamic data) {
  final req = RequestOptions(path: '/api/x');
  return DioException(
    requestOptions: req,
    response: Response(requestOptions: req, statusCode: status, data: data),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  setUpAll(() {
    if (!Directory(_root).existsSync()) {
      fail('Run from the app directory: $_root not found');
    }
  });

  group('auth/me', () {
    test('mentor', () {
      final u = appUserFromJson(J.obj(_load('mentor__auth_me.json')));
      expect(u.id, '6b0b3867b7ac74a5afe3ea75');
      expect(u.firstName, 'Kareem');
      expect(u.lastName, 'Hassan');
      expect(u.fullName, 'Kareem Hassan');
      expect(u.role, UserRole.mentor);
      expect(u.rawRole, 'mentor');
      expect(u.email, 'mentor.test@nub.edu.eg');
      expect(u.mentorId, '6b0b3868b7ac74a5afe3ea76');
      expect(u.studentId, isNull);
      expect(u.companyId, '6b0b3863b7ac74a5afe3ea73');
    });

    test('admin is unsupported in the app', () {
      final u = appUserFromJson(J.obj(_load('admin__auth_me.json')));
      expect(u.id, '6b06ccd84b97a7656dda04d0');
      expect(u.fullName, 'Ahmed Ramy');
      expect(u.role, UserRole.unsupported);
      expect(u.companyId, isNull);
      expect(u.mentorId, isNull);
    });

    test('populated student/mentor objects still give ids', () {
      final u = appUserFromJson({
        'id': 'u1',
        'name': 'Sama Ahmed',
        'role': 'student',
        'student': {'id': 's1', 'department': 'CS', 'universityId': 'U1'},
      });
      expect(u.studentId, 's1');
      expect(u.department, 'CS');
      expect(u.role, UserRole.student);
    });
  });

  group('envelopes', () {
    test('empty paginated lists parse to empty', () {
      for (final f in [
        'mentor__placements.json',
        'mentor__sessions.json',
        'mentor__opportunities.json',
        'mentor__interviews.json',
        'mentor__threads.json',
        'mentor__notifications.json',
        'admin__placements.json',
        'admin__sessions.json',
        'admin__opportunities.json',
        'admin__interviews.json',
        'admin__question-bank.json',
      ]) {
        final body = _load(f);
        expect(J.list(body), isEmpty, reason: f);
      }
      expect(J.total(_load('mentor__placements.json')), 0);
      expect(J.list(_load('mentor__placements.json')).map(placementFromJson).toList(), isEmpty);
    });

    test('notifications unread from envelope', () {
      expect(unreadFromEnvelope(_load('seed/mentor__notifications.json')), 1);
      expect(unreadFromEnvelope(_load('mentor__notifications.json')), 0);
      expect(unreadFromEnvelope(_load('admin__placements.json')), isNull);
    });
  });

  group('notifications', () {
    for (final f in ['seed/mentor__notifications.json', 'seed/admin__notifications.json']) {
      test(f, () {
        final list = J.list(_load(f)).map(appNotificationFromJson).toList();
        expect(list, hasLength(1));
        final n = list.single;
        expect(n.id, isNotEmpty);
        expect(n.title, 'New message');
        expect(n.body, '[APP-TEST] Mentor to college check-in');
        expect(n.category, 'message');
        expect(n.type, 'message');
        expect(n.link, '/threads/6b0c82b10ebdf217311cf7f5');
        expect(n.threadId, '6b0c82b10ebdf217311cf7f5');
        expect(n.read, isFalse);
        expect(n.readAt, isNull);
        expect(n.critical, isFalse);
        expect(n.createdAt, isNotNull);
        expect(n.createdAt!.toUtc().year, 2026);
      });
    }

    test('readAt marks read', () {
      final n = appNotificationFromJson(
          {'id': 'n1', 'title': 't', 'readAt': '2026-11-29T20:00:00.000Z', 'critical': true, 'category': 'x'});
      expect(n.read, isTrue);
      expect(n.readAt, isNotNull);
      expect(n.critical, isTrue);
    });
  });

  group('threads & messages', () {
    for (final f in ['seed/mentor__threads.json', 'seed/admin__threads.json']) {
      test(f, () {
        final t = J.list(_load(f)).map(chatThreadFromJson).single;
        expect(t.id, '6b0c82b10ebdf217311cf7f5');
        expect(t.subject, '[APP-TEST] Mentor to college check-in');
        expect(t.restricted, isFalse);
        expect(t.isTicket, isFalse);
        expect(t.ticketStatus, isNull);
        expect(t.lastMessageAt, isNotNull);
        expect(t.updatedAt, t.lastMessageAt);
        expect(t.participants, isEmpty);
        expect(t.lastMessage, isNull);
      });
    }

    test('create thread response', () {
      final t = chatThreadFromJson({'subject': 'Hi', ...J.obj(_load('seed/create__thread.json'))});
      expect(t.id, '6b0c82b10ebdf217311cf7f5');
      expect(t.subject, 'Hi');
      expect(t.restricted, isFalse);
    });

    for (final f in ['seed/mentor__thread_messages.json', 'seed/admin__thread_messages.json']) {
      test(f, () {
        final body = _load(f);
        expect(J.total(body), isNull); // {items} without paging
        final msgs = J.list(body).map(chatMessageFromJson).toList();
        expect(msgs, hasLength(2));
        expect(msgs[0].id, '6b0c82ba0ebdf217311cf7fd');
        expect(msgs[0].senderId, '6b0b3867b7ac74a5afe3ea75'); // bare user id
        expect(msgs[0].senderName, isEmpty);
        expect(msgs[0].body, startsWith('[APP-TEST] Hello from Kareem'));
        expect(msgs[0].retracted, isFalse);
        expect(msgs[1].senderId, '6b06ccd84b97a7656dda04d0');
        expect(msgs[0].isFrom('6b0b3867b7ac74a5afe3ea75'), isTrue);
        expect(msgs[1].isFrom('6b0b3867b7ac74a5afe3ea75'), isFalse);
        // Oldest → newest.
        expect(msgs[0].createdAt!.isBefore(msgs[1].createdAt!), isTrue);
      });
    }

    test('populated sender object', () {
      final m = chatMessageFromJson({
        'id': 'm1',
        'body': 'x',
        'sender': {'id': 'u9', 'name': 'Kareem Hassan'},
      });
      expect(m.senderId, 'u9');
      expect(m.senderName, 'Kareem Hassan');
    });

    test('create message response', () {
      final m = chatMessageFromJson(J.obj(_load('seed/create__thread_message.json')));
      expect(m.id, '6b0c82ba0ebdf217311cf7fd');
      expect(m.createdAt, isNotNull);
    });
  });

  group('seasons', () {
    test('list', () {
      final list = J.list(_load('admin__seasons.json')).map(seasonFromJson).toList();
      expect(list, isNotEmpty);
      final s = list.first;
      expect(s.id, '6b096ec1a58690bb8bdc8f94');
      expect(s.status, 'Draft');
      expect(s.startDate, isNotNull);
      expect(s.endDate, isNotNull);
      expect(s.maxApplicationsPerStudent, 3);
      expect(s.attendanceThreshold, 75);
      expect(s.passThreshold, 60);
      expect(s.closedAt, isNull);
      expect(J.total(_load('admin__seasons.json')), 24);
    });

    test('published detail', () {
      final s = seasonFromJson(J.obj(_load('seed/admin__season_detail_published.json')));
      expect(s.id, '6b06d1004b97a7656dda0558');
      expect(s.title, 'Season 2026 - 2027');
      expect(s.isPublished, isTrue);
      expect(s.startDate!.toUtc(), DateTime.utc(2026, 12, 1, 9));
      expect(s.isRunning(DateTime.utc(2026, 11, 29)), isFalse);
      expect(s.isRunning(DateTime.utc(2027, 1, 15)), isTrue);
    });

    test('draft detail / create', () {
      for (final f in ['seed/admin__season_detail_draft.json', 'seed/create__season.json']) {
        final s = seasonFromJson(J.obj(_load(f)));
        expect(s.id, '6b0c81350ebdf217311cf73c', reason: f);
        expect(s.title, '[APP-TEST] Fall 2026');
        expect(s.isDraft, isTrue);
      }
    });
  });

  group('students', () {
    test('student record (no userId)', () {
      final s = studentRefFromJson(J.obj(_load('seed/admin__student_detail.json')));
      expect(s.id, '6b0c81570ebdf217311cf75d');
      expect(s.name, '[APP-TEST] Sama Ahmed');
      expect(s.universityId, 'APPTEST0001');
      expect(s.department, 'CS');
      expect(s.track, 'Frontend');
      expect(s.email, 'apptest.sama@nub.edu.eg');
      expect(s.mobile, '01012345671');
      expect(s.userId, isNull);
      expect(s.isAtRisk, isFalse);
      expect(s.atRiskReason, isNull);
    });

    test('list', () {
      final list = J.list(_load('seed/admin__students_apptest.json')).map(studentRefFromJson).toList();
      expect(list.map((s) => s.id), ['6b0c81570ebdf217311cf75d', '6b0c818d0ebdf217311cf788']);
      expect(list[1].name, '[APP-TEST] Omar Mohamed');
      expect(list[1].track, 'Backend');
      final all = J.list(_load('admin__students.json')).map(studentRefFromJson).toList();
      expect(all.first.track, isNull); // "" → null
      expect(all.every((s) => s.id.isNotEmpty), isTrue);
    });

    test('import response', () {
      final m = J.obj(_load('seed/create__students_import.json'));
      expect(J.integer(m, ['imported']), 1);
      expect(J.list(m, ['errors']), isEmpty);
    });
  });

  group('mentors / branches / companies', () {
    test('mentor record', () {
      final m = J.list(_load('admin__mentors.json')).map(mentorProfileFromJson).single;
      expect(m.id, '6b0b3868b7ac74a5afe3ea76');
      expect(m.userId, '6b0b3867b7ac74a5afe3ea75');
      expect(m.name, 'Kareem Hassan');
      expect(m.account, 'mentor.test@nub.edu.eg');
      expect(m.branchId, '6b0b3864b7ac74a5afe3ea74');
      expect(m.tracks, ['Backend']);
      expect(m.isActive, isTrue);
      expect(m.assignedStudents, 0);
    });

    test('branch location {lng, lat}', () {
      final body = _load('seed/admin__branches.json');
      expect(J.total(body), isNull);
      final b = J.list(body).map(branchFromJson).single;
      expect(b.id, '6b0b3864b7ac74a5afe3ea74');
      expect(b.companyId, '6b0b3863b7ac74a5afe3ea73');
      expect(b.name, 'Main Branch');
      expect(b.latitude, 29.074);
      expect(b.longitude, 31.104);
      expect(b.geofenceRadius, 200);
      expect(b.isActive, isTrue);
    });

    test('companies', () {
      final list = J.list(_load('admin__companies.json')).map(companyFromJson).toList();
      expect(list.first.id, '6b0b3863b7ac74a5afe3ea73');
      expect(list.first.name, 'NUB Tech Hub');
      expect(list.first.isApproved, isTrue);
      expect(list.first.contractNumber, 'CNT-001');
      expect(list.first.agreedCapacity, 50);
      expect(list.first.contractEnd, isNotNull);
      final draft = companyFromJson(J.obj(_load('seed/admin__company_detail_draft.json')));
      expect(draft.status, 'Draft');
      expect(draft.contractStart, isNull);
    });

    test('kpis', () {
      final k = kpisFromJson(J.obj(_load('admin__kpis.json')));
      expect(k.atRiskStudents, 0);
      expect(k.placementRate, isNull);
    });
  });

  group('bare-id references (shapes from POST bodies)', () {
    test('placement with bare ids', () {
      final p = placementFromJson({
        'id': 'p1',
        'studentId': '6b0c81570ebdf217311cf75d',
        'mentorId': '6b0b3868b7ac74a5afe3ea76',
        'companyId': '6b0b3863b7ac74a5afe3ea73',
        'opportunityId': 'o1',
        'seasonId': '6b06d1004b97a7656dda0558',
        'track': 'Full Stack',
        'status': 'Pending College Approval',
        'startDate': '2026-12-01T09:00:00.000Z',
      });
      expect(p.id, 'p1');
      expect(p.student.id, '6b0c81570ebdf217311cf75d');
      expect(p.mentorId, '6b0b3868b7ac74a5afe3ea76');
      expect(p.companyId, '6b0b3863b7ac74a5afe3ea73');
      expect(p.companyName, isEmpty); // never the bare id
      expect(p.mentorName, isNull);
      expect(p.opportunityId, 'o1');
      expect(p.seasonId, '6b06d1004b97a7656dda0558');
      expect(p.track, 'Full Stack');
      expect(p.isActive, isFalse);
      expect(p.startDate, isNotNull);
    });

    test('placement with populated refs', () {
      final p = placementFromJson({
        'id': 'p2',
        'studentId': {'id': 's1', 'firstName': 'Sama', 'lastName': 'Ahmed', 'track': 'Frontend', 'isAtRisk': true},
        'mentorId': {'id': 'm1', 'name': 'Kareem Hassan'},
        'companyId': {'id': 'c1', 'name': 'NUB Tech Hub'},
        'opportunityId': {'id': 'o1', 'title': 'Backend Internship'},
        'status': 'Active',
      });
      expect(p.student.id, 's1');
      expect(p.student.name, 'Sama Ahmed');
      expect(p.student.isAtRisk, isTrue);
      expect(p.track, 'Frontend');
      expect(p.mentorName, 'Kareem Hassan');
      expect(p.mentorId, 'm1');
      expect(p.companyName, 'NUB Tech Hub');
      expect(p.companyId, 'c1');
      expect(p.opportunityId, 'o1');
      expect(p.opportunityTitle, 'Backend Internship');
      expect(p.isActive, isTrue);
    });

    test('session with branch geofence', () {
      final s = trainingSessionFromJson({
        'id': 's1',
        'title': 'Kickoff',
        'placementId': {'id': 'p1', 'title': 'x'},
        'branchId': '6b0b3864b7ac74a5afe3ea74',
        'location': {'lng': 31.104, 'lat': 29.074},
        'radius': 200,
        'startTime': '2026-12-01T09:00:00.000Z',
        'endTime': '2026-12-01T11:00:00.000Z',
      });
      expect(s.placementId, 'p1');
      expect(s.branchId, '6b0b3864b7ac74a5afe3ea74');
      expect(s.latitude, 29.074);
      expect(s.longitude, 31.104);
      expect(s.radius, 200);
      expect(s.location, isNull);
    });

    test('opportunity: bare company id and track objects', () {
      final o = opportunityFromJson({
        'id': 'o1',
        'title': 'Backend',
        'companyId': '6b0b3863b7ac74a5afe3ea73',
        'seasonId': 's1',
        'tracks': [
          {'id': 't1', 'title': 'Backend', 'seats': 10, 'mentorId': 'm1'},
          'Frontend',
        ],
      });
      expect(o.companyName, isEmpty);
      expect(o.companyId, '6b0b3863b7ac74a5afe3ea73');
      expect(o.seasonId, 's1');
      expect(o.tracks.map((t) => t.title), ['Backend', 'Frontend']);
      expect(o.tracks.first.mentorId, 'm1');
      expect(o.tracks.first.seats, 10);
    });

    test('application with bare ids', () {
      final a = applicationFromJson({
        'id': 'a1',
        'opportunityId': 'o1',
        'studentId': 'st1',
        'trackId': 't1',
        'status': 'Exam Scheduled',
        'examId': 'e1',
      });
      expect(a.opportunityId, 'o1');
      expect(a.studentId, 'st1');
      expect(a.trackId, 't1');
      expect(a.examId, 'e1');
      expect(a.trackTitle, isNull);
      expect(a.stage, ApplicationStage.assessment);
    });

    test('report states', () {
      DailyReport r(String s) => dailyReportFromJson({'id': 'r', 'status': s, 'studentId': 'st1'});
      expect(r('Submitted').isPending, isTrue);
      expect(r('Approved').isApproved, isTrue);
      expect(r('Returned').isPending, isFalse);
      expect(r('Returned').isReturned, isTrue);
      expect(r('Draft').isPending, isFalse);
      expect(r('Submitted').student.id, 'st1');
    });

    test('J.id prefers the record id over aliases', () {
      expect(J.id({'id': 'own', 'placementId': 'fk'}, ['placementId']), 'own');
      expect(J.id({'placementId': 'alias'}, ['placementId']), 'alias');
    });
  });

  group('ApiException', () {
    test('missing fields keeps the server message', () {
      final body = _load('seed/error__missing_fields_example.json');
      final e = ApiException.from(_dioError(400, body));
      expect(e.code, 'MISSING_FIELDS');
      expect(e.statusCode, 400);
      expect(e.message, 'Missing required fields: placementId, title, startTime, endTime');
      expect(e.missingFields, ['placementId', 'title', 'startTime', 'endTime']);
    });

    test('missing fields appended when the message lacks them', () {
      final e = ApiException.from(_dioError(400, {
        'error': {
          'code': 'MISSING_FIELDS',
          'message': 'Missing required fields',
          'details': {
            'missing': ['contractNumber', 'agreedCapacity']
          }
        }
      }));
      expect(e.message, 'Missing required fields. Missing: contractNumber, agreedCapacity.');
    });

    test('validation errors are surfaced', () {
      final e = ApiException.from(_dioError(400, {
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': 'Invalid student data',
          'details': {
            'errors': ['universityId is required']
          }
        }
      }));
      expect(e.code, 'VALIDATION_ERROR');
      expect(e.message, 'Invalid student data: universityId is required.');
      expect(e.fieldErrors, ['universityId is required']);
    });

    test('role forbidden', () {
      final e = ApiException.from(_dioError(403, _load('seed/error__role_forbidden_example.json')));
      expect(e.code, 'ROLE_FORBIDDEN');
      expect(e.isForbidden, isTrue);
      expect(e.message, 'You do not have permission for this action');
      expect(e.details, isNull);
    });

    test('conflict / invalid participants', () {
      final e1 = ApiException.from(_dioError(409, _load('seed/error__season_publish_another_published.json')));
      expect(e1.code, 'ANOTHER_SEASON_PUBLISHED');
      expect(e1.message, 'Another season is already published');
      final e2 = ApiException.from(_dioError(400, _load('seed/error__thread_inactive_participant.json')));
      expect(e2.code, 'INVALID_PARTICIPANTS');
      expect(e2.message, 'Some participants are not active');
    });

    test('mentor 403 samples', () {
      for (final f in ['mentor__kpis.json', 'mentor__mentors.json', 'mentor__announcements.json']) {
        final e = ApiException.from(_dioError(403, _load(f)));
        expect(e.code, 'ROLE_FORBIDDEN', reason: f);
      }
    });

    test('ngrok offline HTML page', () {
      const html = '<!DOCTYPE html><html><head><title>ngrok</title></head><body>'
          '<p>The endpoint shredder-oak-lair.ngrok-free.dev is offline.</p>'
          '<p>ERR_NGROK_3200</p></body></html>';
      final e = ApiException.from(_dioError(404, html));
      expect(e.code, 'OFFLINE');
      expect(e.isOffline, isTrue);
      expect(e.message, ApiException.offlineMessage);
    });

    test('non-JSON 502 falls back to a status message', () {
      final e = ApiException.from(_dioError(502, '<html>Bad Gateway</html>'));
      expect(e.message, 'Server error.');
      expect(e.statusCode, 502);
    });

    test('network errors', () {
      final e = ApiException.from(DioException(
          requestOptions: RequestOptions(path: '/x'), type: DioExceptionType.connectionError));
      expect(e.isNetwork, isTrue);
    });
  });
}

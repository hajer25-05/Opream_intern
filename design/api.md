# Opream backend API (from Postman collection)

Base URL: https://shredder-oak-lair.ngrok-free.dev (send header `ngrok-skip-browser-warning: 1`). Auth: `Authorization: Bearer <accessToken>`. Response shapes are NOT documented here (backend offline at time of writing) — parse defensively.


## 0. Setup
- `GET /` — Welcome message and entry points.
- `GET /health` — Liveness check.
- `GET /api/ws` — Postman WebSocket request (not HTTP). Open a WebSocket connection to ws://localhost:5000/api/ws and send the first message: {"type":"auth","token":"{{token}}"}. The server replies with {"event":"ready

## 1. Auth
- `POST /api/auth/login` body: `{ "account": "admin@nub.edu.eg", "password": "ChangeMe-Long-Password-123", "rememberMe": false }` — Signs in and saves token and refreshToken as collection variables. Run this first. Email and password come from the body.
- `POST /api/auth/refresh` body: `{ "refreshToken": "<refreshToken>" }` — Handler: auth.refresh Body fields: refreshToken
- `POST /api/auth/logout` body: `{ "refreshToken": "<refreshToken>" }` — Handler: auth.logout Body fields: refreshToken
- `POST /api/auth/forgot-password` body: `{ "account": "user@example.com", "email": "user@example.com" }` — Handler: auth.forgotPassword Body fields: account, email
- `POST /api/auth/reset-password` body: `{ "password": "ChangeMe-Long-Password-123", "confirmPassword": "ChangeMe-Long-Password-123", "token": "{{activationToken}}" }` — Handler: auth.resetPassword Body fields: password, confirmPassword, token
- `POST /api/auth/activate` body: `{ "password": "ChangeMe-Long-Password-123", "confirmPassword": "ChangeMe-Long-Password-123", "token": "{{activationToken}}" }` — Handler: auth.activate Body fields: password, confirmPassword, token
- `GET /api/auth/me` — Handler: auth.me No body fields detected.

## 2. Seasons
- `GET /api/seasons?status=` — Handler: seasons.listSeasons No body fields detected. Query: status
- `POST /api/seasons` body: `{ "title": "Sample title", "startDate": "2026-12-01T09:00:00.000Z", "endDate": "2026-12-01T09:00:00.000Z" }` — Handler: seasons.createSeason Body fields: title, startDate, endDate
- `GET /api/seasons/{{seasonId}}` — Handler: seasons.getSeason No body fields detected.
- `PATCH /api/seasons/{{seasonId}}` body: `{}` — Handler: seasons.updateSeason No body fields detected.
- `POST /api/seasons/{{seasonId}}/publish` body: `{}` — Handler: seasons.publishSeason No body fields detected.
- `POST /api/seasons/{{seasonId}}/close` body: `{ "force": true, "reason": "Reason for this action" }` — Handler: seasons.closeSeason Body fields: force, reason
- `POST /api/seasons/{{seasonId}}/archive` body: `{}` — Handler: seasons.archiveSeason No body fields detected.

## 3. Students
- `GET /api/students?archived=&department=&eligible=&atRisk=&q=` — Handler: students.listStudents No body fields detected. Query: archived, department, eligible, atRisk, q
- `POST /api/students` body: `{ "createLogin": "<createLogin>" }` — Handler: students.createStudent Body fields: createLogin
- `POST /api/students/import` body: `{ "rows": [ { "universityId": "20260001", "nationalId": "29901011234567", "academicEmail": "s1@nub.edu.eg", "firstName": "Ahmed", "lastName": "Ali", "track": "Full Stack", "department": "CS" } ], "dryRun": false, "createLogins": true }` — Handler: students.importStudents Body fields: rows, dryRun, createLogins
- `GET /api/students/{{studentId}}` — Handler: students.getStudent No body fields detected.
- `PATCH /api/students/{{studentId}}` body: `{}` — Handler: students.updateStudent No body fields detected.
- `POST /api/students/{{studentId}}/eligibility` body: `{ "eligible": true, "reason": "Reason for this action" }` — Handler: students.setEligibility Body fields: eligible, reason
- `POST /api/students/{{studentId}}/archive` body: `{ "reason": "Reason for this action" }` — Handler: students.archiveStudent Body fields: reason

## 4. Companies
- `GET /api/companies?status=` — Handler: companies.listCompanies No body fields detected. Query: status
- `POST /api/companies` body: `{ "name": "Sample name", "taxId": "100200300" }` — Handler: companies.createCompany Body fields: name, taxId
- `GET /api/companies/{{companyId}}` — Handler: companies.getCompany No body fields detected.
- `PATCH /api/companies/{{companyId}}` body: `{ "name": "Sample name", "taxId": "100200300" }` — Handler: companies.updateCompany Body fields: name, taxId
- `POST /api/companies/{{companyId}}/submit` body: `{}` — Handler: companies.submitForReview No body fields detected.
- `POST /api/companies/{{companyId}}/approve` body: `{ "adminEmail": "<adminEmail>", "adminFirstName": "<adminFirstName>", "adminLastName": "<adminLastName>" }` — Handler: companies.approveCompany Body fields: adminEmail, adminFirstName, adminLastName
- `POST /api/companies/{{companyId}}/reject` body: `{ "reason": "Reason for this action" }` — Handler: companies.rejectCompany Body fields: reason
- `POST /api/companies/{{companyId}}/contract` body: `{ "reason": "Reason for this action", "endDate": "2026-12-01T09:00:00.000Z" }` — Handler: companies.contractAction Body fields: reason, endDate

## 5. Branches & Mentors
- `GET /api/branches?companyId=` — Handler: bm.listBranches No body fields detected. Query: companyId
- `POST /api/branches` body: `{ "geofenceRadius": 200, "name": "Sample name" }` — Handler: bm.createBranch Body fields: geofenceRadius, name
- `PATCH /api/branches/{{branchId}}` body: `{ "name": "Sample name", "geofenceRadius": 200, "longitude": 31.0994, "latitude": 29.0661, "isActive": true }` — Handler: bm.updateBranch Body fields: name, geofenceRadius, longitude, latitude, isActive
- `GET /api/mentors?companyId=` — Handler: bm.listMentors No body fields detected. Query: companyId
- `POST /api/mentors` body: `{ "branchId": "{{branchId}}", "email": "user@example.com", "tracks": [ { "title": "Backend", "seats": 10, "mentorId": "{{mentorId}}" } ], "firstName": "Ahmed", "lastName": "Ali" }` — Handler: bm.inviteMentor Body fields: branchId, email, tracks, firstName, lastName
- `PATCH /api/mentors/{{mentorId}}` body: `{ "tracks": [ { "title": "Backend", "seats": 10, "mentorId": "{{mentorId}}" } ], "branchId": "{{branchId}}" }` — Handler: bm.updateMentor Body fields: tracks, branchId
- `POST /api/mentors/{{mentorId}}/deactivate` body: `{ "replacementMentorId": "{{replacementMentorId}}" }` — Handler: bm.deactivateMentor Body fields: replacementMentorId

## 6. Opportunities
- `GET /api/opportunities?status=&seasonId=` — Handler: opps.listOpportunities No body fields detected. Query: status, seasonId
- `POST /api/opportunities` body: `{ "seasonId": "{{seasonId}}", "tracks": [ { "title": "Backend", "seats": 10, "mentorId": "{{mentorId}}" } ], "title": "Sample title", "description": "Description text", "departments": "<departments>" }` — Handler: opps.createOpportunity Body fields: seasonId, tracks, title, description, departments
- `GET /api/opportunities/{{opportunityId}}` — Handler: opps.getOpportunity No body fields detected.
- `PATCH /api/opportunities/{{opportunityId}}` body: `{ "title": "Sample title", "description": "Description text", "tracks": [ { "title": "Backend", "seats": 10, "mentorId": "{{mentorId}}" } ], "departments": "<departments>" }` — Handler: opps.updateOpportunity Body fields: title, description, tracks, departments
- `POST /api/opportunities/{{opportunityId}}/submit` body: `{}` — Handler: opps.submitOpportunity No body fields detected.
- `POST /api/opportunities/{{opportunityId}}/approve` body: `{ "notes": "Reviewed by mentor" }` — Handler: opps.approveOpportunity Body fields: notes
- `POST /api/opportunities/{{opportunityId}}/return` body: `{ "notes": "Reviewed by mentor" }` — Handler: opps.returnOpportunity Body fields: notes
- `POST /api/opportunities/{{opportunityId}}/reject` body: `{ "notes": "Reviewed by mentor" }` — Handler: opps.rejectOpportunity Body fields: notes
- `POST /api/opportunities/{{opportunityId}}/pause` body: `{}` — Handler: opps.pauseOpportunity No body fields detected.
- `POST /api/opportunities/{{opportunityId}}/resume` body: `{}` — Handler: opps.resumeOpportunity No body fields detected.
- `POST /api/opportunities/{{opportunityId}}/close` body: `{}` — Handler: opps.closeOpportunity No body fields detected.
- `GET /api/opportunities/{{opportunityId}}/seats` — Handler: apps.seatBoard No body fields detected.
- `GET /api/opportunities/{{opportunityId}}/applicants?opportunityId=&status=&q=` — Handler: apps.applicantBoard No body fields detected. Query: opportunityId, status, q
- `POST /api/opportunities/{{opportunityId}}/apply` body: `{ "opportunityId": "{{opportunityId}}", "trackId": "{{trackId}}" }` — Handler: apps.applyToOpportunity Body fields: opportunityId, trackId
- `GET /api/opportunities/{{opportunityId}}/materials` — Handler: materials.listMaterials No body fields detected.

## 7. Materials
- `POST /api/materials` body: `{ "opportunityId": "{{opportunityId}}", "kind": "file", "title": "Sample title", "visibleFrom": "2026-12-01T09:00:00.000Z", "link": "https://example.com/material.pdf", "dataBase64": "SGVsbG8gT3ByZWFt", "mimeType": "application/pdf" }` — Handler: materials.createMaterial Body fields: opportunityId, kind, title, visibleFrom, link, dataBase64, mimeType
- `GET /api/materials/{{materialId}}/download-link` — Handler: materials.downloadLink No body fields detected.
- `GET /api/materials/{{materialId}}/file?token=` — Handler: materials.streamFile No body fields detected. Query: token
- `POST /api/materials/{{materialId}}/scan-result` body: `{ "status": "Clean" }` — Handler: materials.recordScanResult Body fields: status
- `DELETE /api/materials/{{materialId}}` — Handler: materials.archiveMaterial No body fields detected.

## 8. Applications
- `GET /api/applications/mine` — Handler: apps.myApplications No body fields detected.
- `POST /api/applications/{{applicationId}}/withdraw` body: `{}` — Handler: apps.withdrawApplication No body fields detected.
- `POST /api/applications/{{applicationId}}/decision` body: `{ "decision": "accept", "rejectionCode": "NO_SEAT", "note": "<note>" }` — Handler: apps.decideApplication Body fields: decision, rejectionCode, note
- `POST /api/applications/bulk-decision` body: `{ "ids": "<ids>", "decision": "accept", "rejectionCode": "NO_SEAT", "note": "<note>" }` — Handler: apps.bulkDecision Body fields: ids, decision, rejectionCode, note
- `POST /api/applications/{{applicationId}}/note` body: `{ "text": "Hello team" }` — Handler: apps.addNote Body fields: text
- `POST /api/applications/{{applicationId}}/rating` body: `{ "rating": "<rating>" }` — Handler: apps.rateApplication Body fields: rating
- `GET /api/offers/mine` — Handler: apps.myOffers No body fields detected.
- `POST /api/offers/{{offerId}}/accept` body: `{}` — Handler: apps.acceptOffer No body fields detected.
- `POST /api/offers/{{offerId}}/decline` body: `{}` — Handler: apps.declineOffer No body fields detected.
- `GET /api/admissions/monitor?opportunityId=` — Handler: apps.admissionsMonitor No body fields detected. Query: opportunityId

## 9. Interviews
- `GET /api/interviews?status=` — Handler: interviews.listInterviews No body fields detected. Query: status
- `POST /api/interviews` body: `{ "applicationId": "{{applicationId}}", "interviewerId": "{{interviewerId}}", "scheduledAt": "2026-12-01T09:00:00.000Z", "durationMinutes": 60 }` — Handler: interviews.scheduleInterview Body fields: applicationId, interviewerId, scheduledAt, durationMinutes
- `POST /api/interviews/{{interviewId}}/confirm` body: `{}` — Handler: interviews.confirmInterview No body fields detected.
- `POST /api/interviews/{{interviewId}}/reschedule-request` body: `{ "proposedAt": "2026-12-01T09:00:00.000Z", "reason": "Reason for this action" }` — Handler: interviews.requestReschedule Body fields: proposedAt, reason
- `POST /api/interviews/{{interviewId}}/reschedule` body: `{ "scheduledAt": "2026-12-01T09:00:00.000Z" }` — Handler: interviews.applyReschedule Body fields: scheduledAt
- `POST /api/interviews/{{interviewId}}/complete` body: `{ "score": 80, "notes": "Reviewed by mentor" }` — Handler: interviews.completeInterview Body fields: score, notes
- `GET /api/interviews/{{interviewId}}/calendar.ics` — Handler: interviews.interviewIcs No body fields detected.

## 10. Exams & Question Bank
- `POST /api/exams` body: `{ "opportunityId": "{{opportunityId}}", "questions": [ { "questionText": "What is 2 + 2?", "type": "MCQ", "options": [ "3", "4" ], "correctAnswer": "4", "points": 2 } ], "bankQuestionIds": [ "{{questionBankId}}" ], "title": "Sample title", "durationMinutes": 60 }` — Handler: exams.createExam Body fields: opportunityId, questions, bankQuestionIds, title, durationMinutes
- `POST /api/question-bank` body: `{ "subject": "Backend", "questionText": "What is 2 + 2?", "type": "MCQ" }` — Handler: exams.createBankQuestion Body fields: subject, questionText, type
- `GET /api/question-bank?subject=` — Handler: exams.listBankQuestions No body fields detected. Query: subject
- `PATCH /api/exams/{{examId}}` body: `{ "title": "Sample title", "durationMinutes": 60, "questions": [ { "questionText": "What is 2 + 2?", "type": "MCQ", "options": [ "3", "4" ], "correctAnswer": "4", "points": 2 } ] }` — Handler: exams.updateExam Body fields: title, durationMinutes, questions
- `POST /api/exams/{{examId}}/publish` body: `{}` — Handler: exams.publishExam No body fields detected.
- `GET /api/exams/{{examId}}` — Handler: exams.getExamForStudent No body fields detected.
- `PUT /api/exams/{{examId}}/answers` body: `{ "answers": "<answers>" }` — Handler: exams.autosaveAnswers Body fields: answers
- `POST /api/exams/{{examId}}/submit` body: `{ "answers": "<answers>" }` — Handler: exams.submitExam Body fields: answers
- `GET /api/exams/{{examId}}/result` — Handler: exams.myExamResult No body fields detected.
- `GET /api/exams/{{examId}}/submissions` — Handler: exams.examSubmissions No body fields detected.
- `PATCH /api/exams/submissions/{{examSubmissionId}}/grade` body: `{ "scores": [ { "questionId": "{{questionId}}", "score": 1 } ] }` — Handler: exams.gradeShortAnswers Body fields: scores

## 11. Placements & Training
- `GET /api/placements?status=` — Handler: placements.listPlacements No body fields detected. Query: status
- `POST /api/placements` body: `{ "studentId": "{{studentId}}", "startDate": "2026-12-01T09:00:00.000Z", "endDate": "2026-12-01T09:00:00.000Z", "mentorId": "{{mentorId}}", "opportunityId": "{{opportunityId}}", "seasonId": "{{seasonId}}", "track": "Full Stack" }` — Handler: placements.createPlacement Body fields: studentId, startDate, endDate, mentorId, opportunityId, seasonId, track
- `GET /api/placements/{{placementId}}` — Handler: placements.getPlacement No body fields detected.
- `POST /api/placements/{{placementId}}/approve` body: `{}` — Handler: placements.approvePlacement No body fields detected.
- `POST /api/placements/{{placementId}}/reject` body: `{ "reason": "Reason for this action" }` — Handler: placements.rejectPlacement Body fields: reason
- `POST /api/placements/{{placementId}}/terminate` body: `{}` — Handler: placements.terminatePlacement No body fields detected.
- `POST /api/placements/{{placementId}}/cancel` body: `{}` — Handler: placements.cancelPlacement No body fields detected.
- `POST /api/placements/{{placementId}}/transfer` body: `{ "reason": "Reason for this action", "newCompanyId": "{{newCompanyId}}", "newMentorId": "{{newMentorId}}", "track": "Full Stack" }` — Handler: placements.transferPlacement Body fields: reason, newCompanyId, newMentorId, track
- `GET /api/placements/{{placementId}}/attendance` — Handler: placements.placementAttendance No body fields detected.
- `GET /api/placements/{{placementId}}/tasks` — Handler: training.listTasks No body fields detected.
- `POST /api/placements/{{placementId}}/tasks` body: `{ "weight": 20, "title": "Sample title", "description": "Description text", "maxScore": 100, "dueDate": "2026-12-01T09:00:00.000Z", "allowLateSubmission": true }` — Handler: training.createTask Body fields: weight, title, description, maxScore, dueDate, allowLateSubmission
- `GET /api/placements/{{placementId}}/reports` — Handler: training.listReports No body fields detected.
- `POST /api/placements/{{placementId}}/evaluation/compute` body: `{}` — Handler: training.computeEvaluation No body fields detected.
- `POST /api/placements/{{placementId}}/violations` body: `{ "severity": "High", "description": "Description text" }` — Handler: training.reportViolation Body fields: severity, description
- `POST /api/placements/{{placementId}}/certificate` body: `{}` — Handler: finals.issueCertificate No body fields detected.

## 12. Sessions & Attendance
- `GET /api/sessions?placementId=&from=&to=` — Handler: sessions.listSessions No body fields detected. Query: placementId, from, to
- `POST /api/sessions` body: `{ "startTime": "2026-12-01T09:00:00.000Z", "endTime": "2026-12-01T09:00:00.000Z", "placementId": "{{placementId}}", "branchId": "{{branchId}}", "longitude": 31.0994, "latitude": 29.0661, "title": "Sample title", "radius": 200 }` — Handler: sessions.createSession Body fields: startTime, endTime, placementId, branchId, longitude, latitude, title, radius
- `POST /api/sessions/recurring` body: `{ "weeks": "<weeks>", "durationMinutes": 60, "startTime": "2026-12-01T09:00:00.000Z", "placementId": "{{placementId}}", "branchId": "{{branchId}}", "title": "Sample title" }` — Handler: sessions.createRecurringSession Body fields: weeks, durationMinutes, startTime, placementId, branchId, title
- `PATCH /api/sessions/{{sessionId}}` body: `{ "startTime": "2026-12-01T09:00:00.000Z", "endTime": "2026-12-01T09:00:00.000Z", "title": "Sample title" }` — Handler: sessions.updateSession Body fields: startTime, endTime, title
- `POST /api/sessions/{{sessionId}}/cancel` body: `{ "reason": "Reason for this action" }` — Handler: sessions.cancelSession Body fields: reason
- `GET /api/sessions/{{sessionId}}/qr` — Handler: attendance.sessionQr No body fields detected.
- `GET /api/sessions/{{sessionId}}/attendance` — Handler: attendance.sessionRoster No body fields detected.
- `POST /api/attendance/check-in` body: `{ "sessionId": "{{sessionId}}", "qrToken": "<qrToken>", "isMockLocation": true, "deviceId": "{{deviceId}}", "longitude": 31.0994, "latitude": 29.0661, "accuracy": 10 }` — Handler: attendance.checkIn Body fields: sessionId, qrToken, isMockLocation, deviceId, longitude, latitude, accuracy
- `POST /api/attendance/check-out` body: `{ "sessionId": "{{sessionId}}", "latitude": 29.0661, "longitude": 31.0994 }` — Handler: attendance.checkOut Body fields: sessionId, latitude, longitude
- `POST /api/attendance/manual` body: `{ "sessionId": "{{sessionId}}", "studentId": "{{studentId}}", "status": "Active", "reason": "Reason for this action" }` — Handler: attendance.manualMark Body fields: sessionId, studentId, status, reason
- `POST /api/attendance/excuses` body: `{ "sessionId": "{{sessionId}}", "reason": "Reason for this action" }` — Handler: attendance.submitExcuse Body fields: sessionId, reason
- `POST /api/attendance/{{attendanceId}}/excuse/decision` body: `{ "decision": "accept" }` — Handler: attendance.decideExcuse Body fields: decision
- `POST /api/attendance/corrections` body: `{ "sessionId": "{{sessionId}}", "studentId": "{{studentId}}", "requestedStatus": "<requestedStatus>", "reason": "Reason for this action" }` — Handler: attendance.requestCorrection Body fields: sessionId, studentId, requestedStatus, reason
- `POST /api/attendance/{{attendanceId}}/correction/decision` body: `{ "decision": "accept" }` — Handler: attendance.decideCorrection Body fields: decision

## 13. Tasks & Reports
- `POST /api/tasks/{{taskId}}/submissions` body: `{ "kind": "link", "value": "https://github.com/team/project" }` — Handler: training.submitTask Body fields: kind, value
- `GET /api/tasks/{{taskId}}/submissions` — Handler: training.listSubmissions No body fields detected.
- `POST /api/submissions/{{submissionId}}/grade` body: `{ "score": 80, "feedback": "Good work, keep improving.", "reason": "Reason for this action" }` — Handler: training.gradeSubmission Body fields: score, feedback, reason
- `POST /api/reports` body: `{ "date": "2026-12-01T09:00:00.000Z", "summary": "Worked on the API endpoints today.", "hoursWorked": 8 }` — Handler: training.submitReport Body fields: date, summary, hoursWorked
- `POST /api/reports/{{reportId}}/review` body: `{ "decision": "accept", "feedback": "Good work, keep improving." }` — Handler: training.reviewReport Body fields: decision, feedback

## 14. Evaluation & Violations
- `POST /api/evaluations/{{evaluationId}}/adjust` body: `{ "adjustment": 5, "reason": "Reason for this action" }` — Handler: training.adjustEvaluation Body fields: adjustment, reason
- `POST /api/evaluations/{{evaluationId}}/approve` body: `{}` — Handler: training.approveEvaluation No body fields detected.

## 15. Final Project & Certificates
- `GET /api/certificates/verify/{{certificateNumber}}` — Handler: finals.verifyCertificate No body fields detected.
- `POST /api/final-projects` body: `{ "opportunityId": "{{opportunityId}}", "rubric": [ { "name": "Code quality", "weight": 60 }, { "name": "Presentation", "weight": 40 } ], "title": "Sample title", "description": "Description text", "deadline": "2026-12-01T09:00:00.000Z", "milestones": [ { "title": "Milestone 1", "dueDate": "2026-12-15T00:00:00.000Z" } ] }` — Handler: finals.createProject Body fields: opportunityId, rubric, title, description, deadline, milestones
- `POST /api/final-projects/{{finalProjectId}}/teams` body: `{ "memberStudentIds": [ "{{studentId}}" ], "name": "Sample name" }` — Handler: finals.createTeam Body fields: memberStudentIds, name
- `POST /api/teams/{{teamId}}/lock` body: `{}` — Handler: finals.lockTeam No body fields detected.
- `POST /api/teams/{{teamId}}/submission` body: `{ "kind": "link", "value": "https://github.com/team/project" }` — Handler: finals.submitProject Body fields: kind, value
- `POST /api/teams/{{teamId}}/grade` body: `{ "rubricScores": [ { "name": "Code quality", "score": 80 }, { "name": "Presentation", "score": 70 } ], "score": 80, "feedback": "Good work, keep improving." }` — Handler: finals.gradeTeam Body fields: rubricScores, score, feedback
- `PATCH /api/teams/{{teamId}}/members` body: `{ "reason": "Reason for this action", "memberStudentIds": [ "{{studentId}}" ] }` — Handler: finals.changeMembers Body fields: reason, memberStudentIds
- `POST /api/teams/{{teamId}}/members/{{studentId}}/adjustment` body: `{ "adjustmentPct": 5, "reason": "Reason for this action" }` — Handler: finals.adjustMember Body fields: adjustmentPct, reason
- `POST /api/final-projects/{{finalProjectId}}/milestones/{{milestoneIndex}}/complete` body: `{}` — Handler: finals.completeMilestone No body fields detected.
- `GET /api/certificates/{{certificateId}}/pdf` — Handler: finals.certificatePdfDownload No body fields detected.
- `POST /api/certificates/{{certificateId}}/revoke` body: `{ "reason": "Reason for this action" }` — Handler: finals.revokeCertificate Body fields: reason

## 16. Chat
- `POST /api/threads` body: `{ "participantIds": [ "{{userId}}" ], "subject": "Backend", "isTicket": true }` — Handler: platform.createThread Body fields: participantIds, subject, isTicket
- `GET /api/threads` — Handler: platform.listThreads No body fields detected.
- `POST /api/threads/{{threadId}}/messages` body: `{ "body": "Hello team" }` — Handler: platform.sendMessage Body fields: body
- `GET /api/threads/{{threadId}}/messages` — Handler: platform.listMessages No body fields detected.
- `POST /api/messages/{{messageId}}/retract` body: `{}` — Handler: platform.retractMessage No body fields detected.
- `POST /api/threads/{{threadId}}/convert-to-ticket` body: `{}` — Handler: platform.convertToTicket No body fields detected.
- `POST /api/threads/{{threadId}}/ticket-status` body: `{ "status": "Active" }` — Handler: platform.setTicketStatus Body fields: status

## 17. Notifications
- `GET /api/notifications?unread=` — Handler: platform.listNotifications No body fields detected. Query: unread
- `POST /api/notifications/read` body: `{ "ids": "<ids>" }` — Handler: platform.markNotificationsRead Body fields: ids
- `PUT /api/notifications/preferences` body: `{}` — Handler: platform.updatePreferences No body fields detected.
- `POST /api/announcements` body: `{ "audience": { "kind": "students", "opportunityId": "{{opportunityId}}" }, "companyId": "{{companyId}}", "title": "Sample title", "body": "Hello team" }` — Handler: announcements.createAnnouncement Body fields: audience, companyId, title, body
- `GET /api/announcements` — Handler: announcements.listAnnouncements No body fields detected.
- `POST /api/devices` body: `{ "token": "{{activationToken}}", "platform": "android" }` — Handler: devices.registerDevice Body fields: token, platform
- `DELETE /api/devices/{{deviceToken}}` — Handler: devices.removeDevice No body fields detected.

## 18. KPIs, Exports & Audit
- `GET /api/kpis?companyId=` — Handler: platform.getKpis No body fields detected. Query: companyId
- `POST /api/exports` body: `{ "type": "Full Stack" }` — Handler: exp.createExport Body fields: type
- `GET /api/exports/{{exportId}}` — Handler: exp.getExport No body fields detected.
- `GET /api/exports/{{exportId}}/download` — Handler: exp.downloadExport No body fields detected.
- `GET /api/audit?entity=&action=&entityId=&from=&to=` — Handler: platform.listAudit No body fields detected. Query: entity, action, entityId, from, to

## 19. Realtime
- `GET /api/realtime/stream` — Handler: realtime.streamEvents No body fields detected.

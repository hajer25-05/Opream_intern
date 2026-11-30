# [APP-TEST] seed report (2026-11-29, DEV backend)

**Result: mostly BLOCKED.** Only the season, the 2 students, one [APP-TEST] company (left in Draft) and one
chat thread could be created. Two things the API does not let the admin or mentor do are blocking the
rest:

1. **Every company-side write needs a *company admin* login, and we don't have one.** Admin and mentor both
   get `403 ROLE_FORBIDDEN` on: `POST /api/opportunities`, `/api/placements`, `/api/exams`,
   `/api/question-bank`, `/api/interviews`, `/api/applications/:id/decision`, `/api/mentors`,
   `/api/branches`, `/api/companies/:id/submit`. No company-admin account exists in the creds file. A new
   company can't be pushed to Approved either: admin can't `submit` it (403), and `approve` on a Draft gives
   `409 INVALID_TRANSITION "Cannot move company from \"Draft\" to \"Approved\""`.
2. **New student logins can't be activated from the API.** `createStudent` with `createLogin:true` and
   `import` with `createLogins:true` both return `hasLogin:true`, but no activation token in the body or the
   headers. `forgot-password` returns `202 {"message":"If the account exists, a reset link has been sent."}`
   and the token only goes out by email. The admin realtime stream shows nothing either. There are no
   dev/outbox routes (`/api/users`, `/api/dev/*` → `ROUTE_NOT_FOUND`). Login → `401 INVALID_CREDENTIALS`.
   Starting a thread with the student → `400 INVALID_PARTICIPANTS "Some participants are not active"`.

Because opportunities and placements need the company role, and applications, offer acceptance, task
submission and reports need a student login, nothing from step 3 onwards could be created. That covers
opportunities, exam, applications, offers, placements, sessions, tasks, reports and interviews.

### To unblock (needs the backend owner)
- **Student activation tokens.** Get the tokens for `apptest.sama@nub.edu.eg` and `apptest.omar@nub.edu.eg`
  from the backend mail log or DB. Activation mails went out at about 19:47 and 19:48 UTC. Reset mails for
  Sama (19:48) and Omar (19:52) were also triggered. Then call
  `POST /api/auth/activate {token, password, confirmPassword}` (the intended password is in the scratchpad creds file).
- **A company-admin login for NUB Tech Hub** (company `6b0b3863b7ac74a5afe3ea73`). With that, steps 3–7 can
  be re-run. The scripts are in the session scratchpad (`seed/lib.mjs`, `seed/q.mjs`). They keep
  `state.json` and cache tokens to avoid the login rate limit.

## Created records (all ours)
| Entity | id | Notes |
|---|---|---|
| Season "[APP-TEST] Fall 2026" | `6b0c81350ebdf217311cf73c` | 2026-10-01 → 2027-02-28. Status **Draft**. Publish failed: `409 ANOTHER_SEASON_PUBLISHED "Another season is already published"` (only one Published season is allowed). |
| (reused) Season "Season 2026 - 2027" | `6b06d1004b97a7656dda0558` | Pre-existing and **Published**, 2026-12-01 → 2027-02-01. It does not cover today (11-29). It was planned for the opportunities. |
| Student "[APP-TEST] Sama Ahmed" | `6b0c81570ebdf217311cf75d` | universityId APPTEST0001, CS, track Frontend, `apptest.sama@nub.edu.eg`. hasLogin=true, **not activated**. |
| Student "[APP-TEST] Omar Mohamed" | `6b0c818d0ebdf217311cf788` | universityId APPTEST0002, CS, track Backend, `apptest.omar@nub.edu.eg`. Created via import. **Not activated**. |
| Company "[APP-TEST] Company" | `6b0c826b0ebdf217311cf7d3` | Stuck in Draft (see above). Harmless. |
| Thread "[APP-TEST] Mentor to college check-in" | `6b0c82b10ebdf217311cf7f5` | Kareem ↔ admin (Ahmed Ramy). Messages `6b0c82ba0ebdf217311cf7fd` (mentor) and `6b0c82bd0ebdf217311cf805` (admin). Each produced a "New message" notification for the other party. |

Side effect to know about: a probe `PATCH /api/students/6b0c8157…` with `{password, confirmPassword}`
returned 200 but **ignored the fields**. The audit log still stored the body verbatim (`STUDENT_UPDATED`,
`after:{password:"<the value sent>",…}`). That's a backend issue: it audit-logs raw request bodies,
including password-like fields.

## Steps status
| # | Step | Status |
|---|---|---|
| 1 | Season create + publish | Create OK. Publish failed (`ANOTHER_SEASON_PUBLISHED`). Fallback: existing Published season `6b06d100…`. |
| 2 | 2 students with logins | Records created. **Logins unusable** (no activation token). |
| 3 | Opportunities submit → approve | **Blocked.** `403 ROLE_FORBIDDEN` for admin and mentor (company role only). |
| 4 | Exam | **Blocked.** `POST /api/exams` → 403 for admin and mentor. Also needs an opportunity. |
| 5 | Applications | **Blocked.** No opportunities and no student login. |
| 6 | Accept → offer → placement | **Blocked.** Decisions and `POST /api/placements` → 403 for admin and mentor. |
| 7 | Sessions, tasks, submission, report, interview | **Blocked.** No placement. Mentor *is* allowed to create sessions and tasks (see below). |
| 8 | Chat thread mentor ↔ student | Student not active → used mentor ↔ admin instead. OK. |

## Permission and validation facts found (empty-body probes)
- `POST /api/sessions`: mentor allowed, admin 403. Required: `placementId, title, startTime, endTime`
  (`MISSING_FIELDS`).
- `POST /api/sessions/recurring`: mentor allowed. Required: `placementId, title, startTime`.
- `POST /api/placements/:id/tasks`: mentor allowed. Required: `title, maxScore, dueDate`.
- `POST /api/placements/:id/approve`: admin allowed (404 `NOT_FOUND "Placement not found"` for an unknown
  id). The college approves placements.
- `POST /api/reports`: mentor 403 (student only). `POST /api/interviews`: admin and mentor 403 (company).
- `GET /api/branches?companyId=`: admin OK, **mentor 403**. The mentor app cannot list branches, so it must
  get the branch and geofence some other way (e.g. from the session or placement payload).
- `POST /api/students` requires `universityId` (`400 VALIDATION_ERROR "Invalid student data"`,
  `details.errors:["universityId is required"]`).
- Company approve requires `contractNumber, agreedCapacity, startDate, endDate` (`MISSING_FIELDS` with
  `details.missing[]`).
- Error shapes: `{error:{code,message,details?}}`. `details` is `{missing:[...]}` for `MISSING_FIELDS`, or
  `{errors:[...]}` for `VALIDATION_ERROR`.
- Login rate limit: about 10 logins/IP/minute → `RATE_LIMITED "Too many requests, slow down"`. The app
  should reuse tokens and never re-login per request.

## Field names as actually returned (from the files in this folder)
- **Season**: `{id, title, status, startDate, endDate, maxApplicationsPerStudent, attendanceThreshold, passThreshold, closedAt}`. Status values seen: `Draft`, `Published`.
- **Student (admin)**: `{id, universityId, nationalId, academicEmail, firstName, lastName, department, track, mobile, personalEmail, isEligible, eligibilityReason, isArchived, isAtRisk, atRiskReason, hasLogin}`. There is no userId.
- **Import response**: dryRun → `{dryRun:true, total, valid, invalid, errors[]}`; real → `{dryRun:false, total, imported, invalid, errors[]}`.
- **Company**: `{id, name, taxId, status, rejectionReason, contract:{contractNumber, agreedCapacity, startDate, endDate, status, statusReason}, storage:{usedBytes, quotaBytes}}`.
- **Branch**: `{id, companyId, name, location:{lng, lat}, geofenceRadius, isActive}`. The list is `{items:[...]}` with **no** page fields. NUB Main Branch is at lat 29.074, lng 31.104, radius 200.
- **Thread (list item)**: `{id, subject, restricted, isTicket, ticketStatus, lastMessageAt}`. There are **no participants and no last-message preview**. The list is paginated `{page, limit, total, items}`.
- **Create thread** → `{id, restricted, isTicket}`.
- **Message**: `{id, sender, body, retracted, createdAt}`. `sender` is a **userId string** with no name, so the app must map it (compare with `auth/me.id`). The list is `{items:[...]}` with **no** pagination fields. Ordered oldest → newest.
- **Create message** → `{id, createdAt}` only.
- **Notification**: `{id, category, title, body, link, readAt, createdAt, critical}`. Example: category `"message"`, link `"/threads/<id>"`. The list is `{page, limit, total, unread, items}`.

Placements, sessions and opportunities as seen by the mentor are still empty (`total:0`). The files are
saved anyway so the empty-envelope shape is captured.

## State machines (SRS §29; NOT verified against the API because of the blocks above)
- Season: Draft → Published → Closed → Archived. **Verified: only one Published season at a time.**
- Company: Draft → (company submits) Under Review → Approved. **Verified: admin can't approve from Draft.**
- Opportunity: Draft → Pending Approval → Approved → Published (⇄ Paused) → Closed. Pending Approval → Rejected or back to Draft (returned).
- Application: Submitted → Screening → Exam Scheduled → Exam Passed | Exam Failed → Interview Scheduled → Accepted | Waitlisted | Rejected. Withdrawn is allowed before acceptance.
- Placement: Pending College Approval → Active → Completed; Active → Transferred | Cancelled | Terminated.
- Report: Draft, Submitted, Approved, Returned. The date can't be in the future and must fall inside the placement period. So no report is possible before 2026-12-01 in the reused season.

## Files
- `create__*.json`: create responses (season, student, students_import, company, thread, thread_message).
- `error__*.json`: real error bodies (season publish conflict, ROLE_FORBIDDEN, MISSING_FIELDS, inactive participant).
- `mentor__threads.json`, `mentor__thread_messages.json`, `mentor__notifications.json`, plus empty `mentor__placements.json`, `mentor__sessions.json`, `mentor__opportunities.json`.
- `admin__*.json`: threads, thread_messages, notifications, season details (draft and published), student detail, APP-TEST students list, draft company, branches.
- Not produced (blocked): all `student__*` files, plus `mentor__placement_detail`, `mentor__placement_attendance`, `mentor__placement_tasks`, `mentor__task_submissions` and `mentor__placement_reports`.

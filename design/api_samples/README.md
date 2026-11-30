# Real API response facts (probed 2026-11-29, read-only GETs)

Files here are raw responses: `<role>__<path>.json`.

- Login `POST /api/auth/login` → `{accessToken, refreshToken, tokenType:"Bearer", expiresIn:1800, user:{id, name, role, companyId}}`.
- `GET /api/auth/me` → `{id, name, role, companyId, account, student: "<studentId>"|null, mentor: "<mentorId>"|null}`.
  `role` is lowercase: `student` | `mentor` | `admin` | (company admin). Users have a single `name` (no first/last) — AppUser splits it.
- Lists are paginated envelopes: `{page, limit, total, items:[...]}` (notifications add `unread`). `J.list(res)` handles it. Pass `?page=&limit=` for more.
- Errors: `{error:{code, message}}` e.g. `INVALID_CREDENTIALS`, `NO_TOKEN`, `ROLE_FORBIDDEN`, `ROUTE_NOT_FOUND` — `ApiException.message` shows `message`.
- Mentor is FORBIDDEN (403) on `/api/kpis`, `/api/announcements`, `/api/mentors`, `/api/applications/mine`. Mentor CAN read `/api/placements`, `/api/sessions`, `/api/notifications`, `/api/threads`, `/api/opportunities`, `/api/interviews` (all scoped, currently empty).
  → Mentor Reports KPI tiles must be computed client-side from placements/reports/attendance, NOT from /api/kpis.
- Student record (admin view): `{id, universityId, nationalId, academicEmail, firstName, lastName, department, track, mobile, personalEmail, isEligible, eligibilityReason, isArchived, isAtRisk, atRiskReason, hasLogin}`.
- Mentor record: `{id, userId, name, account, branchId, tracks:["Backend"], isActive, assignedStudents}`.
- Company: `{id, name, taxId, status, contract:{...}}`. Season: `{id, title, status, startDate, endDate, maxApplicationsPerStudent, attendanceThreshold, passThreshold}`.
- The dev database currently has NO opportunities, placements, sessions, applications — every screen must have a good empty state.

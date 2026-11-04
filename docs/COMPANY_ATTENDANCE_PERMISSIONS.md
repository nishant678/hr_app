# Company app settings and attendance permissions

## Admin workflow

Open **App Settings** from the superadmin sidebar, select a company in the
**Company** dropdown, change **Face Attendance** and **Task**, then click
**Save Changes**. Permission controls are no longer shown in the Companies table
or company create/edit form. The definitions, labels and saved company values
load from the API; the old global dummy toggles were removed.

- Face Attendance ON: both check-in and check-out require registered-selfie
  verification through the existing Python face pipeline.
- Face Attendance OFF: check-in/check-out submit directly, without opening a
  camera or calling Python.
- Task ON/OFF: the independent task permission is cached and controls visibility
  of the existing Tasks drawer entry. Task management itself is still the
  existing placeholder; this change does not create a task CRUD module.

New companies default to both permissions OFF. Existing saved permissions are
preserved, rather than silently assigning or revoking access for every company.
Only superadmins can save company app permissions.

## APIs

```http
GET /api/super-admin/app-settings
Authorization: Bearer <superadmin token>
```

Returns `companies` and dynamic `permissions` definitions with `key`, `label`,
`description` and `responseField`.

```http
PUT /api/super-admin/companies/7/permissions
Authorization: Bearer <superadmin token>
Content-Type: application/json

{"face_attendense": false, "task": true}
```

The old request field `faceVerificationAttendance` is accepted as an alias;
new settings use `face_attendense` consistently. An omitted `task` preserves its
current value for older admin clients.

After login, Flutter calls `GET /api/master-data`. Example:

```json
{
  "success": true,
  "message": "Master data fetched",
  "data": {
    "userId": 42,
    "companyId": 7,
    "companyName": "Example Company",
    "attendance": {
      "enabled": true,
      "face_attendense": false
    },
    "permissions": {"task": true}
  }
}
```

The server derives company and policy from the authenticated user. Clients
cannot choose another company or turn off verification in an attendance request.
Inactive/no-company users receive `attendance.enabled=false` and task access off.

## Mobile persistence and routing

The complete master-data API response is stored in the Isar `MasterDataCache`
collection, keyed by user ID, with company ID and UTC sync time. Login waits for
sync/persistence; splash refreshes existing sessions. Home and Attendance use the
same `AttendanceActionService`, which refreshes the policy, reads it back from
local DB, and opens the face screen only when `attendance.face_attendense=true`.
A failed refresh cannot authorize direct attendance using stale permissions.

The Tasks menu listens to the current persisted master data. Account switching
clears its in-memory state, logout awaits cache cleanup, and another user/company
cannot reuse an earlier account's response.

Profile photo updates skip Python when face attendance is off. They reset an old
face template so it cannot remain associated with a changed profile photo.

## Database and running

Company columns are `face_verification_attendance` and `task_enabled`. Both new
column defaults are false. Hibernate `ddl-auto=update` creates the task column;
`src/main/resources/db/company-attendance-permissions.sql` also contains an
explicit migration, including changing the old face column's database default.
The normal company-create service explicitly supplies false for new companies.
No migration changes the saved true/false values of existing companies.

Restart the existing IDE backend, refresh the dashboard and fully restart/rebuild
the Flutter app, then log in again. A coordinated backend/mobile update is needed
because master-data now uses the nested attendance format above. No additional
background servers are started by these changes.

## Verification

Selected tests passed:

- Backend: 18 attendance regressions, 4 company policy tests, 7 HTTP/security
  tests, 1 profile regression and 1 real PostgreSQL permission persistence test.
- Flutter: 9 master-data tests plus 3 HTTP error-handling regressions, including
  actual Isar close/reopen/cleanup and independent task/face values.
- Dashboard: 5 App Settings UI tests for dynamic loading, company switching,
  saving both permissions, rejected saves and retry.

Database fixtures roll back, without recording real employee attendance. Flutter
HTTP/cache tests use unchanged source copies in `.dart_tool/permission_regression`
to avoid compiling unrelated Windows OpenCV hooks; native Isar persistence is
exercised with the installed Windows DLL.

```powershell
# Dashboard
npm run test:permissions
npm run build

# Backend
.\mvnw.cmd '-Dtest=FaceAttendanceFlowTest,ProfileEnrollmentTest,CompanyPermissionsTest,CompanyPermissionsSecurityTest' test
```

The database integration test requires `FACE_TEST_DB=true`. Flutter analysis has
no errors; existing unrelated warnings/info items remain.

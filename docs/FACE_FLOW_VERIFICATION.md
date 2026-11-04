# Profile selfie and attendance verification

Verified locally on 5 November 2026.

## Changes

- Profile upload and initial enrollment use one Spring profile-photo request.
  The app no longer calls registration a second time or hides its failure.
- Spring validates the new selfie before changing the profile photo and face
  enrollment. Valid profile updates replace the existing active enrollment;
  rejected replacements preserve it. Database changes share a transaction.
- PostgreSQL `vector(512)` now has an explicit text converter/cast. A real database
  round-trip reproduced the previous JDBC-array failure and verified the repair.
- Both check-in and check-out require a fresh image, call the same Python
  validation pipeline, and compare against the PostgreSQL enrollment. They no
  longer use the legacy Python SQLite store or enroll the probe automatically.
- Python uses the same ArcFace alignment/embedding for enrollment and probes,
  a dedicated mask classifier, 3D-landmark pose, and face-crop quality checks.
- Profile capture now shares attendance's streaming face guidance/countdown.
  Python performs authoritative mask, blur and identity validation on capture.
- HTTP 400/422 validation messages reach the UI instead of causing an invalid
  Map-to-AppException cast. Multipart token retries clone their request data.

## Verification results

| Check | Result |
|---|---|
| Backend flow regression tests | 14 passed |
| Rejected profile photo does not save a file or change the old photo | Passed |
| PostgreSQL embedding insert/read in rollback transaction | Passed |
| Real Python + PostgreSQL profile update, repeat update, check-in, check-out and masked replacement | Passed |
| Python image/face-count/mask/face-crop blur/lighting tests | 11 passed |
| Flutter network response tests | 3 passed |
| Real saved selfie | Accepted |
| Gaussian-blurred version of that selfie | Rejected: FACE_BLURRY |
| Public mask evaluation image | Rejected: MASK_DETECTED (0.9944 mask probability) |
| Two-face image | Rejected: MULTIPLE_FACES |
| Unrelated real portrait, raw ArcFace comparison | Score -0.0376, below 0.50 match threshold |
| Debug APK build | Passed |
| Motorola edge 50 fusion install/startup | Passed; app process remained running, no fatal Flutter exception observed |

The network tests ran against unchanged network/session source copies in
`.dart_tool/network_regression`, using a minimal Flutter package. This avoids
compiling the unrelated Windows OpenCV native dependency for HTTP-only tests.
The normal regression source is `test/network_api_service_test.dart`.

Backend integration tests create temporary company/user/attendance fixtures and
roll their transactions back. File storage is mocked in that integration test;
real Python HTTP processing and PostgreSQL persistence are exercised. No real
employee attendance is checked in or out by these tests.

Warm Python requests in the integration run took approximately 0.9 seconds;
first startup takes longer while models load. This is an observation on this
machine, not a latency guarantee.

## Running

Python: `face_verification_service/start_service.bat` starts port 8000 and verifies
the pinned mask model. Spring uses `app.face-verify.base-url=http://127.0.0.1:8000`.
The packaged backend runs with `java -jar target/demo-0.0.1-SNAPSHOT.jar` on 8080.
The phone and PC must share the LAN; Flutter currently calls `10.97.100.61:8080`.
Updated Python and Spring services were restarted locally after verification.

From `hr_app`:

```powershell
flutter run -d ZA222RXL2K
```

Reproduce Python tests from the Python project:

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\.venv\Scripts\python.exe -m pytest tests -q
```

Run backend unit regressions from the backend project:

```powershell
.\mvnw.cmd '-Dtest=FaceAttendanceFlowTest,ProfileEnrollmentTest' test
```

Database tests require explicit `FACE_TEST_DB=true`. The real Python integration
also requires an updated Python server on 8001, `FACE_TEST_SELFIE` pointing to a
clear local selfie, and the mask evaluation fixture described in its test.

## Limits

This does not replace a human camera walkthrough with the user's actual face,
mask, lighting and motion on the phone. The phone installation/startup was tested;
camera capture was validated through shared code and stored-image tests.

Single-image liveness remains heuristic, not a hardened replay/print defense.
Mask classification is probabilistic and needs broader device/environment testing.
Existing unrelated analyzer warnings and future Gradle support warnings remain.

Mask model provenance and MIT notice: `face_verification_service/models/MASK_MODEL_NOTICE.md`.

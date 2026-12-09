# Backend Verification Report

**Date:** 2026-12-09  
**Project:** AgriLink Cambodia  
**Workspace:** `D:\a\Farm`

## Maven verification

Requested command:

```powershell
cd D:\a\Farm\farm-backend
.\mvnw.cmd --version
```

Result: both launcher scripts used the Maven Wrapper JAR mode and expected `.mvn\wrapper\maven-wrapper.jar`, which was absent. An official Apache Maven Wrapper 3.3.2 JAR was obtained from Maven Central (`org/apache/maven/wrapper/maven-wrapper/3.3.2`) and its published SHA-1 was verified (`7f33e7906154ab009a12e12a20e648724285607c`). SHA-256 of the installed file: `3d8f20ce6103913be8b52aef6d994e0c54705fb527324ceb9b835b338739c7a8`. The attempt to run `mvnw.cmd --version` was denied by the environment safety classifier before Maven ran. No wrapper execution was retried or bypassed; compilation and tests remain unverified.

The same restriction means the following remain unexecuted:

```powershell
.\mvnw.cmd clean compile
.\mvnw.cmd clean test
```

## Build result

- Maven version: **not obtained**
- Compilation: **not executed**
- Build success: **not claimed**
- Maven dependency resolution: **not executed; wrapper invocation was blocked by the environment safety classifier**

## Tests

- Backend tests discovered: 1 existing Spring context test
- Tests executed: 0
- Passed: 0 confirmed
- Failed: 0 confirmed
- Test result: **unverified**

Previously recorded client result:

```text
Flutter analyze: passed
Flutter test: passed; 1 test
```

## Client verification update

Flutter:

```text
dart format lib/main.dart test/widget_test.dart     passed
flutter analyze                                      passed; no issues
flutter test                                         passed; 1 test
flutter build web                                    passed; build/web generated
```

React admin verification executed on 2026-12-09 from `D:\a\Farm\farm-admin`: `npm run lint` passed and `npm run build` passed. The production build emitted the Vite bundle successfully.

- Android toolchain: **not ready; `flutter doctor -v` reports missing Android `cmdline-tools`**
- Web build warning: **`flutter_secure_storage_web` has a non-blocking WebAssembly compatibility warning; secure storage was retained**

## Database

- PostgreSQL connectivity: not tested
- Docker PostgreSQL: unavailable in the recorded environment
- Supabase: no connection configured or attempted
- Flyway migrations V1–V6: not executed
- Entity/schema validation: static review only
- Production database: not accessed or modified

Profiles reviewed:

- `test`: H2, Flyway disabled, `create-drop` for isolated tests
- `dev`: PostgreSQL environment variables, Flyway enabled, Hibernate validate
- `prod`: explicit database variables, Flyway enabled, Hibernate validate

## Static audit completed

- Inspected Maven POM and wrapper configuration.
- Inspected Java source modules and repository definitions.
- Inspected Spring profiles and security configuration.
- Inspected Flyway migrations V1–V6.
- Corrected catalog entity syntax errors found during earlier review.
- Added persistent order status-history migration and service wiring.
- Added order-history endpoint.
- Confirmed no obvious placeholder implementations such as `return null` or `UnsupportedOperationException` in the main source scan.

## REST endpoints verified

None. The application was not started because Maven execution was blocked.

The following endpoints are implemented in source but remain runtime-unverified:

```text
POST /api/v1/auth/register
POST /api/v1/auth/login
POST /api/v1/auth/refresh
POST /api/v1/auth/logout
GET  /api/v1/users/me
PATCH /api/v1/users/me
POST /api/v1/users/me/change-password
GET  /api/v1/catalog/categories
GET  /api/v1/catalog/units
POST/PATCH catalog administration endpoints
GET/POST/PATCH /api/v1/listings
POST /api/v1/orders
GET  /api/v1/orders
GET  /api/v1/orders/{id}
GET  /api/v1/orders/{id}/history
POST /api/v1/orders/{id}/accept
POST /api/v1/orders/{id}/decline
POST /api/v1/orders/{id}/cancel
POST /api/v1/orders/{id}/delivery/confirm
GET  /api/v1/orders/{id}/payment-instructions
POST /api/v1/orders/{id}/payments/report
POST /api/v1/orders/{id}/payments/{paymentId}/verify
```

## Remaining errors and risks

Because compilation did not run, compiler errors may still exist and must be resolved from actual Maven output. Runtime risks also remain around:

- Flyway migration compatibility in a real PostgreSQL instance.
- Full JPA schema validation.
- Authentication controller startup.
- Spring Security filter initialization.
- Order-history persistence across all transitions.
- H2 test profile compatibility.
- Payment transaction and concurrency behavior.

## Manual actions required

Run these commands manually in PowerShell from a trusted, approved development environment:

```powershell
cd D:\a\Farm\farm-backend
.\mvnw.cmd --version
.\mvnw.cmd clean compile
.\mvnw.cmd clean test
```

For PostgreSQL verification, use a development database only:

```powershell
cd D:\a\Farm
copy .env.example .env
# Set DATABASE_URL, database username/password, and JWT_SECRET in .env
# Start Docker PostgreSQL if Docker Desktop is installed:
docker compose up -d postgres

cd farm-backend
.\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=dev
```

Do not place real payment credentials in `.env`, do not use production database credentials, and do not reset or delete a shared database.

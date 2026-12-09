# Backend readiness report

**Date:** 2026-12-09

## Module classification

| Module | Status | Evidence/limitation |
|---|---|---|
| JWT login and registration | Implemented but unverified | Source exists; Maven/runtime not available |
| Refresh token rotation/logout | Implemented but unverified | V4 schema and service exist |
| User profile/password API | Implemented but unverified | `/users/me` source exists |
| Farmer/buyer profile API | Implemented but unverified | Added profile entities/controllers/services using V1 profile tables; DTO responses and role checks |
| Catalog listing/admin mutation | Implemented but unverified | Catalog controller/service source exists |
| Listings CRUD/search | Implemented but unverified | Added category, price, quantity, availability, sorting and bounded pagination filters |
| Image storage | Implemented but unverified | Added StorageService, local filesystem adapter, V7 image metadata, upload/delete/primary APIs |
| Order creation/accept/decline | Implemented but unverified | Source exists |
| Cancellation/stock release | Partially implemented | Source exists; reason/history integration incomplete |
| Delivery confirmation | Implemented but unverified | Persistent delivery entity exists |
| Order status history writes | Partially implemented | Entity exists; transition writes are not fully wired |
| TEST payment reporting/verification | Implemented but unverified | Trusted matching and DTO exist |
| Payment provider abstraction/expiry | Implemented but unverified | Mock provider and expiry handling remain runtime-unverified; no scheduler has been verified |
| Farmer/buyer dashboards | Implemented but unverified | Added farmer sales/outstanding/recent-transaction summary and admin dashboard metrics |
| Admin management/reporting | Implemented but unverified | Added admin user status, listing moderation, issue submission and resolution APIs |
| OpenAPI/Postman | Partially implemented | Springdoc dependency/config exists; collection/examples remain |

## Client verification

The Flutter app currently verifies as a DEMO shell with a separate LIVE API foundation; repository wiring into the feature screens remains incomplete. The React admin app has DEMO pages and a guarded LIVE API boundary; live endpoint compatibility remains runtime-unverified.

## Actual verification

Previously verified:

```text
flutter pub get    passed
flutter analyze    passed
flutter test       passed; 1 test
```

Not verified:

```text
Maven clean compile
Maven clean test
Flyway migrations
PostgreSQL connectivity
Spring Boot startup
REST smoke tests
Swagger runtime
Live API end-to-end workflow
Android APK
Browser visual testing/screenshots
```

Maven Wrapper execution stopped before Maven because `.mvn\wrapper\maven-wrapper.jar` is missing. No backend build or test pass is claimed. Flutter web and React admin checks passed on 2026-12-09; the Flutter web build retained a non-blocking `flutter_secure_storage_web` WebAssembly warning.

## Main blockers

1. Supply or regenerate the missing Maven Wrapper JAR in an approved development environment, then run the manual Maven commands.
2. Configure a development PostgreSQL connection and run Flyway/startup verification.
3. Complete Flutter live repository wiring and runtime authentication flow.
4. Replace admin LIVE raw-JSON/no-op sections with verified backend endpoints.
5. Add and execute backend, Flutter repository, and React interaction tests.

## Manual commands

```powershell
cd D:\a\Farm\farm-backend
.\mvnw.cmd clean test
```

With PostgreSQL available:

```powershell
cd D:\a\Farm
copy .env.example .env
docker compose up -d postgres
cd farm-backend
.\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=dev
```

The backend must not be pointed at a production database during local testing.

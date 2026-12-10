# FarmZ progress

## FarmZ rename and verification

On 2026-12-09, AgriLink Cambodia became FarmZ (ហ្វាមហ្ស៊ី). The proposal and blueprint remain historical scope documents. Flutter and React checks passed, installed Maven passed two Spring/H2 tests, and both clients ran in Chrome. Earlier entries retain their original verification status. [Current verification](VERIFICATION_REPORT.md)

## Current LIVE implementation status — 2026-12-09

- Flutter now selects DEMO or LIVE explicitly. LIVE source includes role-specific farmer/buyer navigation, listings, orders, delivery confirmation, payment reporting, issue reporting, farmer sales and profile screens. Current tests/build results are recorded in `docs/implementation-checklist.md`; source-level coverage does not establish successful server integration.
- React LIVE provides backend-backed dashboard, users, listing moderation and issue reports. Order/delivery/payment and catalog/profile/settings coverage is being completed; unsupported sections must remain explicitly unavailable until an API-backed screen exists.
- Backend source includes admin monitoring routes for orders, delivery snapshots, payment records and verification audits, plus a TEST-only simulated trusted transaction path. Maven compile/tests and all API runtime behavior remain unverified.
- Endpoint coverage and intended access are listed in `docs/api-contract.md`; no endpoint has been REST-smoke-tested in this environment.
- No PostgreSQL was configured or modified; no real-money payment path, Supabase project, or GitHub push was attempted.


- Replaced generated Flutter counter app with a Khmer-first farmer/buyer demo shell.
- Added role switching, mobile navigation, marketplace cards, order cards, sales cards, profile/settings entries and clearly labelled DEMO MODE.
- Replaced the minimal admin placeholder with a responsive dashboard demo including sidebar navigation, KPI cards, sales visualization, order-status visualization and recent orders.
- Added UI/UX, screen-map, demo, deployment, database, user manual and final handover documents.
- Updated `.env.example` with safe DB/Supabase placeholders.
- Flutter checks actually passed: `dart format`, `flutter analyze`, `flutter test`, and `flutter build web`.
- Live API integration, backend runtime verification, React package/build verification and Android APK remain unverified.

## Phase 8 mobile architecture and interaction increment

- Refactored Flutter into separate app, feature, shared-widget and demo-store files; `main.dart` now only boots the app.
- Added a shared in-memory demo repository/state layer with reset, role switching, product search, order requests, farmer accept/decline, delivery confirmation, TEST payment reporting and demo payment verification actions.
- Added interactive buyer marketplace search/request flow and farmer order/sales actions.
- Preserved explicit `DEMO MODE` and `TEST` payment labels; no live API fallback was added.
- Verification actually passed on 2026-12-09: `dart format lib test`, `flutter analyze`, `flutter test` (1 test), and `flutter build web`.
- Backend, live API integration, React verification, Android APK and PostgreSQL/Flyway remain unverified.

## Phase 9 React administration increment

- Replaced the single-file dashboard placeholder navigation with functional pages for dashboard, users, listings, categories, units, orders, payments, reports, profile and settings.
- Added typed admin domain models, isolated demo fixtures and a mutable `DemoAdminStore` for user activation, listing moderation, catalog additions, TEST payment verification and issue resolution.
- Added explicit DEMO MODE and TEST-only payment notices; buyer payment references remain untrusted until administrator verification.
- Added strict TypeScript/Vite configuration and a separate live API service boundary. LIVE mode is documented not to fall back to demo data.
- Added missing React type/Axios dependencies and generated the package lock through `npm install`.
- Verification passed on 2026-12-09: `npm run lint` and `npm run build` from `D:\a\Farm\farm-admin`.
- React Router, TanStack Query, Recharts and Lucide were not added because the current functional implementation does not require them and dependency execution should remain evidence-based.

## Phase 9 backend foundation increment

- Added farmer and buyer profile entities, repositories, role-checked update APIs and public DTO read APIs using the existing V1 profile tables.
- Extended listings with backend filters for category, price range, minimum quantity, availability, sorting and bounded pagination.
- Added V7 migration for product image timestamps, primary-image state and unique primary-image enforcement.
- Added `StorageService` and local filesystem adapter with traversal protection, content-type validation and 5 MB size limit.
- Added product image metadata/upload/delete/primary-selection endpoints with farmer ownership authorization.
- Source-level changes are implemented but backend compilation, migration execution and runtime tests remain unverified because Maven/PostgreSQL have not run.

## Phase 9 reporting and payment increment

- Added Flyway V9 issue-report fields for resolution notes, resolved timestamps and resolving administrator.
- Added authenticated `POST /reports`, admin `GET /admin/reports`, and admin `PATCH /admin/reports/{id}` source APIs with DTO responses and ownership checks.
- Added TEST-only payment-provider abstraction, simulated instruction response, trusted transaction matching, expiry state, duplicate prevention and verification audit source. No real payment processing or payable QR generation was added.
- React admin lint/build continue to pass after explicit DEMO/LIVE routing and API guards.
- Backend source remains uncompiled and runtime-unverified because the Maven command was denied by the environment safety classifier.

## Phase 10 dashboard and administration increment

- Added role-protected `/admin/dashboard` statistics and order-status summary endpoint.
- Added `/farmer/sales` verified sales, outstanding payment and recent transaction summary endpoint.
- Added admin user listing and account activation/deactivation endpoints.
- Added admin listing moderation endpoints for active/closed status.
- Updated API contract and readiness classifications; all backend claims remain runtime-unverified until Maven/PostgreSQL can run.
- React admin `npm run lint` and `npm run build` passed again after the live-mode integration changes.

## Phase 10 Flutter live foundation and QA increment

- Added explicit Flutter `AppMode.demo` and `AppMode.live` configuration.
- Added Dio API client with timeouts, bearer-token injection, synchronized refresh-token rotation and session cleanup.
- Added secure token storage using `flutter_secure_storage`.
- Added repositories for authentication, profiles, marketplace, orders, delivery, payments, dashboards and issue reports.
- Preserved the existing interactive demo store; LIVE mode does not silently fall back to demo data.
- `flutter pub get`, `dart format lib test`, `flutter analyze`, `flutter test` and `flutter build web` passed on 2026-12-09.
- Web build reported a WebAssembly compatibility warning from `flutter_secure_storage_web`; the normal web build completed successfully.
- React admin `npm run lint` and `npm run build` passed after the Phase 10 routing/live-mode changes.
- Backend source now includes dashboards, farmer sales, admin user/listing management and the V1–V9 migration set, but Maven compilation, PostgreSQL/Flyway execution and REST runtime tests remain blocked/unverified.

## Backend stabilization status

**Date:** 2026-12-09

## Work completed in Phase 5

- Audited existing Java source, Flyway migrations and API documentation.
- Added migration V6 for previous status, transition reason and order-history indexing.
- Added persistent `OrderStatusHistory` DTO and repository query.
- Wired status-history records for order creation, acceptance, decline, cancellation and delivery completion.
- Added `GET /api/v1/orders/{id}/history` with order-party authorization.
- Added current-user profile and password-change APIs in the prior increment.
- Added catalog read/admin mutation APIs in the prior increment.
- Corrected catalog entity syntax defects discovered during audit.
- Preserved `ddl-auto=validate` and versioned Flyway migrations.

## Phase 6 verification status

- Read and audited the backend POM, Maven Wrapper configuration, Java sources, Spring profiles, tests and Flyway V1–V6.
- Attempted `cd D:\a\Farm\farm-backend && ./mvnw.cmd --version` once.
- The environment safety classifier blocked Maven Wrapper execution before Maven ran.
- No Maven version, compilation, test, Flyway, PostgreSQL, startup or REST success is claimed.
- Created `docs/VERIFICATION_REPORT.md` with the exact blocker, verified/unverified classifications and manual commands.


The backend has still not compiled or started in this environment. Maven Wrapper execution was previously blocked by the environment safety classifier, and Docker/PostgreSQL were unavailable. Static source review was performed, but it is not a substitute for compilation or runtime testing.

No claim is made that V6 has run successfully or that the full transaction flow works in a live database.

## Required verification

```powershell
cd D:\a\Farm\farm-backend
.\mvnw.cmd clean test
```

Then with a safe local database:

```powershell
cd D:\a\Farm
copy .env.example .env
docker compose up -d postgres
cd farm-backend
.\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=dev
```

Run migrations only against the intended development database. Do not use production credentials.


## Marketplace and TEST payment increment — 2026-12-10

DEMO and LIVE share the FarmZ marketplace banner and updated palette. LIVE supports pull-to-refresh and pagination. Both modes validate order quantities in Khmer and English before submission. The DEMO farmer dashboard opens Orders, and LIVE TEST payment reporting requires the currency supplied in the backend instructions.

Flutter analysis, seven tests, and the JavaScript web build passed. The Wasm dry run flagged the secure-storage web dependency. The suite includes mocked LIVE pagination and recovery from an invalid DEMO order quantity. Admin lint and build passed. Cached Maven ran two Spring/H2 tests, including the order, delivery, trusted TEST payment and farmer sales flow. The Windows wrapper JAR lacks a main manifest attribute. Flyway is disabled in the H2 test profile.


## Mobile UI redesign — 2026-12-10

Updated DEMO and LIVE presentation across authentication, marketplace browsing, listing details, farmer dashboard and sales, listings, orders, TEST payment instructions and profile. The redesign adds bundled farm and DEMO produce photography, responsive produce cards, a listing detail route and reusable cover and status widgets. The existing quantity dialog and order submission are available from listing details.


## LIVE mobile and PostgreSQL — 2026-12-10

FarmZ Mobile now starts in LIVE mode by default. The local Spring Boot API connected to the existing Supabase PostgreSQL database with TLS hostname verification and Hibernate schema validation. The local web origin passed CORS preflight and sign-in rejected an unknown account with HTTP 401. Read-only SQL confirmed Flyway history V1–V9 and zero listings. This run did not apply migrations or create records.

# Final handover

## Current deliverables

- Spring Boot modular backend source and Flyway migrations V1–V9
- Flutter Khmer-first feature-based demo app with shared local demo state
- Interactive buyer/farmer marketplace, order, delivery and TEST payment demo flows
- React admin feature-based source with functional DEMO MODE management pages
- React admin demo store for users, listings, catalog, orders, TEST payments and issue resolution
- React admin `npm install`, `npm run lint` and `npm run build` verified on 2026-12-09

- Flutter LIVE mode now has role-specific farmer/buyer navigation with listing, sales, order, delivery, payment-report, issue-report and profile source flows; runtime API behavior remains unverified
- Backend admin monitoring routes for orders, deliveries, payments and verification audit are implemented in source; Maven compilation/runtime remain unverified
- React LIVE mode currently provides dashboard, user, listing and issue-report screens; other LIVE sections are being connected to supported backend APIs
- Endpoint inventory is maintained in `docs/api-contract.md`; routes listed there are source contracts, not runtime-tested claims


## Verified

- Flutter formatting
- Flutter analysis
- Flutter widget tests (2 tests passed on 2026-12-09)

- Flutter web build
- Flutter `flutter pub get` after live API dependencies
- React `npm install`
- React `npm run lint`
- React `npm run build`

## Unverified or blocked

- Backend Maven compilation/tests (not successfully executed; execution remains unverified)


- PostgreSQL/Flyway execution
- Spring Boot startup and REST smoke tests
- Live API end-to-end workflow
- Browser visual testing and screenshots
- Android APK build (Android `cmdline-tools` missing)

## Handover rule

Use TEST payment data only. Configure PostgreSQL and credentials outside source control, run backend tests before presenting live integration, and preserve the distinction between demo mode and API mode.

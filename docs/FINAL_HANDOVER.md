# FarmZ final handover

- FarmZ Mobile includes DEMO and LIVE buyer/farmer flows. LIVE registration uses the API, and profile edits use the endpoints for the signed-in role.
- FarmZ Admin includes DEMO and LIVE modes. Delivery monitoring is in Orders. Payment records and verification audit are in Payments. Administrative settings use deployment configuration.
- FarmZ API uses the same endpoint paths, database defaults and migrations. The TEST simulator derives trusted records from order-generated payment instructions.

Flutter and React checks passed. Chrome smoke checks ran both UIs. Installed Maven compiled the API and passed two Spring/H2 tests. [Verification report](VERIFICATION_REPORT.md)

PostgreSQL/Flyway, native packaging and the deployed LIVE workflow remain pending. [Database setup](DATABASE_SETUP.md) · [Run commands](../README.md)


## Mobile reference increment — 2026-12-10

The marketplace uses the Magic Patterns public preview as inspiration for the shared green banner and light surfaces. LIVE browsing supports refresh and multiple result pages, and DEMO and LIVE order dialogs validate available quantity. The LIVE TEST payment report shows and submits the currency supplied by the backend.

From farm-mobile, run `flutter run -d chrome` for DEMO or `flutter run -d chrome --dart-define=MOBILE_APP_MODE=LIVE --dart-define=MOBILE_API_BASE_URL=http://localhost:8080/api/v1` with a running API. Set the address to match the intended development endpoint.

The full mobile brief remains open, including onboarding, the supplied mascot, richer product and farmer details, advanced filters, and complete role-specific workflow coverage. The listing response currently supplies no description or primary image, and its location field is null. PostgreSQL and the deployed API were not exercised. Android release packaging awaits SDK command-line tools. No new visual screenshots were captured for this increment.


## Mobile UI redesign — 2026-12-10

The existing Flutter screens now share the visual patterns from the Magic Patterns canvas. Launch DEMO with `flutter run -d chrome` in farm-mobile. Use the preceding LIVE launch command with a running API. The local visual inspection covered the source canvas. Browser access interruptions prevented completing an app screenshot pass. The missing Android SDK command-line tools still prevent release APK verification.


## LIVE mobile and PostgreSQL — 2026-12-10

The local LIVE web app runs at http://localhost:8081/ and calls the Spring Boot API on http://localhost:8080/api/v1. Use a real Farmer or Buyer account or register in the app. The configured database had zero listings during verification. The database and API sign-in rejection were verified. Successful login and marketplace writes on the remote database were not exercised. KHQR remains TEST only.

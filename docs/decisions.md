# Decisions and assumptions

## Spring Boot package organization

FarmZ keeps feature packages under `com.agrilink`. Features place controllers and DTOs in `api`, workflow logic in `service`, entities and enums in `domain`, and Spring Data interfaces in `repository`. Delivery classes live with orders. The TEST payment provider has its own package within payments. Shared infrastructure keeps dedicated packages.

## Supabase PostgreSQL profile

FarmZ connects through the supplied Supabase session pooler with verified TLS and uses a dedicated `farmz` schema. The PostgreSQL password and existing FarmZ JWT secret come from the environment. The latest configuration check ran with Flyway disabled.

## D-006 — FarmZ rename and verification

Package IDs, auth storage keys, database defaults, Flyway migrations and API paths retain compatibility. Use `farmz_db` for a new local database. The original proposal and blueprint retain their names and contents. Installed Maven ran the backend checks with H2 after the wrapper failed at the JAR launcher. PostgreSQL setup and Flyway verification remain with the owner. The TEST simulator derives its trusted record from order-generated instructions.

## D-001 — Proposal scope authority

**Date:** 2026-12-09  
**Decision:** The Farm Marketplace Project Proposal is the scope authority. The blueprint is treated as an implementation recommendation and clarification source.  
**Reason:** The supplied master prompt explicitly requires this hierarchy.

## D-002 — KHQR is test-only

**Date:** 2026-12-09  
**Decision:** Implement only a labelled simulator/test adapter. Buyer reports remain `REPORTED`; verification requires a trusted test record matching order, final amount, currency and unique reference.  
**Reason:** Production payment integration is outside the proposal baseline.

## D-003 — Toolchain blockers

**Date:** 2026-12-09  
**Decision:** Record missing Maven/Gradle and Docker instead of claiming backend builds, migrations or PostgreSQL startup.  
**Reason:** Those tools were not available in the workspace inspection.

## D-004 — Schema baseline

**Date:** 2026-12-09  
**Decision:** Start from the blueprint's 15 core tables. Any normalization or audit-table additions must be documented here before implementation.

## D-005 — Pilot boundaries

**Date:** 2026-12-09  
**Decision:** Keep one farmer per order, one pilot community, one produce category and one buyer group in the baseline. Community, crop and participants remain to be confirmed by the project team.

## Flutter language selection

Khmer is the default for DEMO and LIVE to match the marketplace proposal. The language menu switches both modes between Khmer and English, and the selection is stored locally on supported platforms. Flutter translates app labels, known statuses, validation messages, and seeded DEMO content. LIVE user-entered content and free-form server messages are displayed as supplied. Simulated payments keep the TEST label in both languages.

## Flutter mobile interface refresh

FarmZ uses a shared Cupertino tab bar and a green palette across Flutter platforms. The redesign groups account settings and gives listings separate space for product details, stock, price, and the order action. Both Khmer and English use the same layout and retain the existing language selector.

## Farmer dashboard scope

The Flutter farmer Home tab provides the operational overview in DEMO and LIVE. LIVE uses the existing farmer sales, own listings, and orders endpoints. Each endpoint can fail independently, and unavailable metrics use a dash. The dashboard links to the existing listings and orders screens for full workflows. DEMO treats products with stock as active. LIVE uses listing status and shows backend aggregate amounts without assigning a currency that the sales endpoint does not supply. Per-order amounts retain their currency codes. Payment metrics are labelled TEST.

## Admin dashboard scope

The FarmZ Admin dashboard uses the existing admin endpoints in LIVE and the in-session store in DEMO. The overview links to the existing management screens for moderation, deliveries, reports, and the TEST verification audit. Each LIVE data source can fail independently, with unavailable counts shown as a dash. Verified TEST amounts are grouped by currency. The DEMO fixtures use USD and provide no delivery confirmation records. LIVE settings remain deployment-managed. The admin interface uses English.


## Magic Patterns mobile reference

The public [FarmZ canvas preview](https://www.magicpatterns.com/os/eAy3B8ayYkgRMB7nwnTCUR?file=9Uz2qbP8SsK6mMrkKezPov) informed the shared marketplace banner and theme. The interactive canvas was unavailable through the browser host. The banner uses the existing FarmZ mark. The official mascot described in the brief was absent from the mobile assets. LIVE pagination uses Spring page metadata. The quantity dialog validates against displayed stock and the backend remains authoritative when the order is submitted. TEST payment reports use the currency supplied by the backend.


## Mobile design reference review

The Magic Patterns canvas was inspected in Chrome. Its seven visible frames cover authentication, marketplace, order details, listing details, KHQR, the farmer dashboard and new listings. The Flutter redesign follows the photo-led headers, compact produce grid and dark green summary panels across the screens available in the app. Generated sample product photos are attached to DEMO fixtures. LIVE listing photos use images supplied by the API. The KHQR interface retains its TEST-only presentation.


## LIVE mobile and PostgreSQL — 2026-12-10

LIVE is the default mobile entry point. Explicit DEMO mode is retained for offline testing. The verification API used the existing Supabase configuration and ignored local secret files, with Flyway disabled for this launch. Read-only SQL confirmed the existing V1–V9 migration history.
## Local backend configuration

- The ignored `farm-backend/src/main/resources/config/application.properties` stores the local PostgreSQL connection settings, JWT lifetime, and browser origins. Maven excludes the file from build artifacts.
- Database passwords and the JWT signing secret come from the environment. Supabase retains its session pooler, verified TLS, and `farmz` schema.
- The local properties file defaults to the Supabase profile and scopes its JDBC settings to that profile. An explicitly selected profile takes precedence.
- `application.yml` omits `sslrootcert` from base configuration so non-Supabase profiles do not receive an empty `sslrootcert` property; the `supabase` profile caps HikariCP at 5 connections (`minimum-idle=1`) to stay within session-pooler client limits.


## Mobile screenshot reference

The screenshot guides the sign-in, marketplace, and LIVE order-detail layouts. Sign-in uses the existing email and password flow. The order detail uses API quantities and order states, with a final amount shown when the API returns it. The accepted-orders banner links buyers to their orders because the list API does not identify which party has confirmed delivery. Marketplace cards reuse existing DEMO photos and display LIVE photos when present in the listing payload.


## Mobile registration role selection — 2026-12-10

Registration requires an explicit Buyer or Farmer choice. The role cards describe each account type. Confirmation is checked in Flutter and stays out of the API payload. The existing backend requires a role and restricts public administrator registration.


## Farmer dashboard, listing editor and profile reference — 2026-12-10

The mobile redesign uses the existing LIVE endpoints. The listing editor exposes title, price, quantity and creation currency. The backend assigns category and unit defaults and retains currency during edits. The editor does not expose photo, harvest, location or draft controls because this create/edit request cannot persist them. The dashboard displays the aggregate supplied by the sales endpoint and keeps currency codes on individual transactions. Profile details use the farm and buyer fields supplied by the API.


## Mobile selection controls — 2026-12-10

Mobile language selection from the app bar and DEMO profile uses a bottom sheet. Listing actions use a bottom sheet and require dialog confirmation before closing a listing. Existing visible choices, such as registration roles and listing currency, remain directly selectable.


## Account personal details — 2026-12-10

New buyer and farmer registrations require a full name. Account owners can save their name from mobile or admin Profile and can omit or clear their date of birth and sex. Existing accounts can sign in and add a name themselves. V10 keeps the legacy name column nullable so migration does not invent personal names or block those accounts. Public profiles and admin user listings omit the optional personal fields. Admin user listings show the account name for identification.


## Mobile profile redesign — 2026-12-10

Farmer statistics use the authenticated orders and own-listings endpoints. Buyer activity uses the authenticated order list. Active orders are requested, accepted, delivered or awaiting payment. Purchase history shows completed orders with their API amounts and currencies. Farm descriptions appear if the API supplies one. Farm information changes use the existing farmer profile endpoint.

Profile support links to the existing issue-report endpoint and About FarmZ. The repo has no owner-provided mascot asset, supported address-management screen or policy pages, so About uses the existing FarmZ mark and the unsupported entries are omitted.

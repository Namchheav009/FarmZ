# Final master checklist

## Verified in this environment

- [x] Flutter source formatted
- [x] Flutter analyzer passed
- [x] Flutter widget test passed
- [x] Flutter web build passed
- [x] Flutter feature-based file structure created
- [x] Flutter shared demo state/actions created
- [x] Interactive demo marketplace, order, delivery and TEST payment flows created
- [x] Khmer-first demo navigation shell created
- [x] Farmer/buyer demo role switching created
- [x] React admin feature pages are functional in DEMO MODE
- [x] React admin demo store supports user, listing, catalog, payment and issue actions
- [x] React admin TypeScript lint passed on 2026-12-09
- [x] React admin production build passed on 2026-12-09
- [x] React admin dependencies installed with `npm install` on 2026-12-09
- [x] React admin explicit DEMO/LIVE login boundary added
- [x] React admin live API requests do not fall back to demo data
- [x] Backend profile source modules added (runtime unverified)
- [x] Backend advanced listing filter source added (runtime unverified)
- [x] Backend local image storage and image metadata source added (runtime unverified)
- [x] Backend TEST payment provider, expiry and verification-audit source added (runtime unverified)
- [x] Backend issue reporting and admin resolution source added (runtime unverified)
- [x] Backend dashboard and farmer sales summary source added (runtime unverified)
- [x] Backend admin user status and listing moderation source added (runtime unverified)
- [x] UI/UX design system documented
- [x] Mobile/admin screen maps documented
- [x] Demo, deployment, database and handover docs created

## Implemented but unverified

- [x] React admin LIVE catalog management uses `/catalog/categories` and `/catalog/units` CRUD/active endpoints
- [x] React admin LIVE profile email/password uses `/users/me` endpoints; unsupported settings remains explicit
- [x] React admin LIVE orders, deliveries and payment/audit screens use `/admin/orders`, `/admin/orders/deliveries`, `/admin/payments` and `/admin/payments/verifications`; payment verification intentionally has no UI action without trusted simulator reference

- [x] React admin LIVE catalog management uses `/catalog/categories` and `/catalog/units` CRUD/active endpoints
- [x] React admin LIVE profile email/password uses `/users/me` endpoints; unsupported settings remains explicit
- [x] React admin LIVE orders, deliveries and payment/audit screens use `/admin/orders`, `/admin/orders/deliveries`, `/admin/payments` and `/admin/payments/verifications`; payment verification intentionally has no UI action without trusted simulator reference
- [x] React admin live listing path corrected to `/admin/listings` to match backend controller
- [ ] Backend test suite execution; Maven invocation has not completed successfully in this environment
- [ ] PostgreSQL/Flyway execution
- [ ] Spring Boot startup and REST smoke tests
- [ ] Live authentication/listing/order/payment workflow

## Partially implemented

- [ ] Backend reporting and admin issue APIs runtime verification

- [x] Backend image storage source implemented; runtime unverified
- [x] Backend farmer/buyer profile source implemented; runtime unverified
- [x] React LIVE dashboard, users, listing moderation and issue resolution use supported APIs; unsupported LIVE navigation shows explicit unavailable states
- [x] Flutter LIVE path has role-specific farmer/buyer navigation and source screens for marketplace/listings, orders, delivery, payment reporting, issue reporting, farmer sales and profile; backend runtime integration remains unverified

- [ ] Flutter login-session resume/logout UX and complete end-to-end role-specific LIVE workflows

- [ ] Flutter tests currently cover demo shell and a mocked marketplace repository contract; auth, token refresh, order lifecycle and LIVE widgets remain untested


## Blocked/manual

- [x] Flutter live API foundation added: explicit mode, Dio client, secure tokens and repositories
- [x] Flutter dependency resolution and full verification passed on 2026-12-09
- [x] React npm install/lint/build verified on 2026-12-09
- [ ] Maven Wrapper execution: official JAR restored and checksum verified; execution blocked by environment safety classifier

- [ ] Android APK build (Android `cmdline-tools` missing)
- [ ] Browser visual testing and screenshots

## Recommended next action

Run the manual Maven commands in `docs/VERIFICATION_REPORT.md`, configure a development PostgreSQL database, then connect the Flutter and React API clients only after backend endpoints pass runtime checks.


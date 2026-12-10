# FarmZ verification report

Verification date **2026-12-09**

| Target | Actual result |
|---|---|
| Flutter | `flutter pub get`, `dart format lib test`, and `flutter analyze` passed. `flutter test` passed 2 tests. `flutter build web` passed with the existing WebAssembly dry-run warning from secure storage. |
| React | `npm.cmd run lint` and `npm.cmd run build` passed. The package has no configured automated test script. |
| Windows Maven Wrapper | Version, clean compile and clean test each failed at the JAR launcher with `no main manifest attribute`. |
| Installed Maven | Java 21 compilation and `clean compile test` passed using the IntelliJ Maven distribution. Both Spring/H2 tests passed. |

The H2 integration tests exercised buyer and farmer credentials, logout and refresh-token revocation, farmer listing creation and editing, cancellation, decline, stock reservation and settlement, mutual delivery confirmation, final totals, history, duplicate reports, rejection of untrusted TEST evidence, verified completion and sales updates. This test profile disables Flyway.

Chrome checked the mobile DEMO marketplace and brand drawer. Admin checks covered protected routing, failed and successful DEMO sign-in, section navigation, narrow layout and logout. A separate Chrome pass checked mocked LIVE requests for dashboard, users, listings, categories, units, orders, deliveries, payments, verification audit, issues and profile.

Chrome also exercised Flutter LIVE buyer sign-in, marketplace requests and logout, plus farmer registration and requests for the farmer's own listings and sales. These checks used mocked API responses.

[Mobile marketplace](screenshots/farmz-mobile-marketplace.png) · [Mobile branding drawer](screenshots/farmz-mobile-brand.png) · [Admin login](screenshots/farmz-admin-login.png) · [Admin dashboard](screenshots/farmz-admin-dashboard.png)

[Mobile LIVE sign-in](screenshots/farmz-mobile-live-login.png) · [Mobile LIVE registration](screenshots/farmz-mobile-live-register.png)

PostgreSQL, Flyway, deployed REST workflows, uploaded image delivery and native builds remain pending. See [database setup](DATABASE_SETUP.md).

# AgriLink Cambodia

Khmer-first agricultural marketplace prototype for a final-year Business IT and FinTech project.

## Current status

The project includes a Khmer-first Flutter farmer/buyer app with interactive DEMO MODE and an explicit LIVE API foundation, a responsive React admin application with DEMO/LIVE mode boundaries, Spring Boot backend source with Flyway migrations V1–V9, and integration/handover documentation.

**Verified in this environment:** Flutter dependency resolution, formatting, `flutter analyze`, Flutter widget test, Flutter web build, React `npm install`, `npm run lint`, and `npm run build`.  
**Not verified:** Spring Boot/Maven, PostgreSQL/Flyway, live REST workflow, browser visual testing, and Android APK.

## Modules

- `farm-mobile/` — Flutter farmer/buyer demo shell
- `farm-backend/` — Spring Boot modular monolith REST API
- `farm-admin/` — React/TypeScript admin demo dashboard
- `database/` — schema and setup documentation
- `design/` — ERD and design tokens
- `docs/` — setup, API, testing, integration and handover documentation

## Run the verified mobile demo

```powershell
cd D:\a\Farm\farm-mobile
flutter pub get
flutter run -d chrome
```

The app opens in buyer demo mode. Use the drawer to switch to farmer mode. Demo values are labelled and are not connected to PostgreSQL.

## Run the admin demo

```powershell
cd D:\a\Farm\farm-admin
npm install
npm run dev
```

The admin app supports explicit DEMO MODE login with `admin@agrilink.test` / `demo-admin` and LIVE API login using `VITE_API_BASE_URL`. LIVE mode never falls back to demo data.

## Run the backend manually

```powershell
cd D:\a\Farm\farm-backend
.\mvnw.cmd clean test
.\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=dev
```

Configure a development PostgreSQL or Supabase PostgreSQL connection using `.env.example`. Never commit `.env` or use production credentials during testing.

## Scope guardrails

The proposal is the scope authority. KHQR is a labelled test/simulator workflow only. A buyer-reported payment is never treated as verified without a restricted backend verifier matching order, amount, currency and unique reference. No live payment credentials or payable production QR codes are used.

## Documentation

Start with:

- `docs/FINAL_HANDOVER.md`
- `docs/BACKEND_READINESS.md`
- `docs/VERIFICATION_REPORT.md`
- `docs/DEMO_GUIDE.md`
- `docs/FLUTTER_INTEGRATION.md`
- `docs/ADMIN_INTEGRATION.md`

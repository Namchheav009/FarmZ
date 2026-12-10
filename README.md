# FarmZ

**ហ្វាមហ្ស៊ី · From Farm to Market.**

Agricultural Marketplace & Digital Payment Platform.

Khmer-first agricultural marketplace prototype for a final-year Business IT and FinTech project.

## Current status

The project includes a Khmer-first Flutter farmer and buyer app that launches in LIVE mode, a React admin application with DEMO and LIVE modes, and a Spring Boot REST API backed by PostgreSQL.

The Spring Boot API connected to the configured Supabase PostgreSQL database and validated its existing schema. Its Flyway history contains V1–V9. See the [handover](docs/FINAL_HANDOVER.md) for the scope of runtime verification.

## Modules

- `farm-mobile/` — Flutter farmer and buyer marketplace
- `farm-backend/` — Spring Boot modular monolith REST API
- `farm-admin/` — React/TypeScript admin demo dashboard
- `database/` — schema and setup documentation
- `design/` — ERD and design tokens
- `docs/` — setup, API, testing, integration and handover documentation

## Run FarmZ Mobile

```powershell
cd D:\a\Farm\farm-mobile
flutter pub get
flutter run -d chrome --web-hostname=localhost --web-port=8081
```

The app opens at LIVE sign-in and uses FarmZ API on port 8080. Start the API with the database configuration below. To use a different API host, pass `--dart-define=MOBILE_API_BASE_URL=https://your-api-host/api/v1`. The optional offline demo requires `--dart-define=MOBILE_APP_MODE=DEMO`.

## Run the admin demo

```powershell
cd D:\a\Farm\farm-admin
npm install
npm run dev
```

The admin app supports explicit DEMO MODE login with `admin@farmz.test` / `demo-admin` and LIVE API login using `VITE_API_BASE_URL`. LIVE mode never falls back to demo data.

## Run FarmZ API

```powershell
cd D:\a\Farm\farm-backend
mvn clean compile test
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

Configure an owner-managed PostgreSQL database using the [FarmZ database setup](docs/DATABASE_SETUP.md). Use Java 21 and installed Maven. The Windows wrapper currently fails at the JAR launcher.

For FarmZ Admin LIVE, run from `farm-admin` and select LIVE API at sign-in:

```powershell
$env:VITE_API_BASE_URL = 'http://localhost:8080/api/v1'
npm.cmd run dev -- --host localhost
```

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

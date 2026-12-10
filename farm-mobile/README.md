# FarmZ Mobile

FarmZ opens in LIVE mode and connects to the Spring Boot REST API. Spring Boot owns the PostgreSQL connection and all database credentials. Sign in or create a farmer or buyer account to use the marketplace.

Start the API using the [database setup](../docs/DATABASE_SETUP.md). Then run this command from `farm-mobile`.

```powershell
flutter run -d chrome --web-hostname=localhost --web-port=8081
```

The local API defaults to `http://localhost:8080/api/v1` on web and `http://10.0.2.2:8080/api/v1` on the Android emulator. Set `--dart-define=MOBILE_API_BASE_URL=https://your-api-host/api/v1` for a physical device or release build. Hosted web deployments also need their frontend origin in the backend's `FARMZ_ALLOWED_ORIGINS`.

The isolated offline demo is available with `--dart-define=MOBILE_APP_MODE=DEMO`. KHQR payments remain labelled TEST.

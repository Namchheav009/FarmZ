# FarmZ deployment guide

## Backend

Build with Java 21 and installed Maven:

```powershell
cd farm-backend
mvn clean package
```

Provide `DATABASE_URL`, database credentials, `JWT_SECRET` and `API_PORT` through the hosting environment. Set `FARMZ_ALLOWED_ORIGINS` to the deployed browser origins. Use the production Spring profile and HTTPS at the reverse proxy. [Database setup](DATABASE_SETUP.md)

## Admin

```powershell
cd farm-admin
npm install
npm run build
```

Serve `dist/` from a static host or Nginx and set the API base URL at build time.

## Mobile

```powershell
cd farm-mobile
flutter pub get
flutter build web
flutter build apk
```

The Android build requires a complete Android SDK command-line toolchain. Do not deploy the TEST payment simulator as a live payment service.

# Local setup

## Prerequisites

- Java 21
- Maven 3.9+ or Gradle 8+ (not installed during initial inspection)
- Flutter stable and Dart
- Node.js/npm
- Docker Desktop (not installed during initial inspection)

## Configuration

Copy `.env.example` to `.env` and replace development-only values. Never commit `.env`.

## PostgreSQL

After Docker Desktop is installed and running:

```text
docker compose up -d postgres
```

Flyway migrations will be configured in `farm-backend/` and must be run against this local database only.

## Client commands

Flutter:

```text
cd farm-mobile
flutter pub get
flutter analyze
flutter test
```

Admin:

```text
cd farm-admin
npm install
npm run lint
npm run build
```

These commands have not been reported as passing until actually run.

# Database documentation

PostgreSQL is the canonical local database. Flyway migrations live in `farm-backend/src/main/resources/db/migration/`.

## Migration sequence

- `V1__create_core_schema.sql` creates the 15 proposed core tables, UUID keys, foreign keys, checks, timestamps and indexes.
- `V2__seed_demo_catalog.sql` adds non-sensitive vegetable and kilogram catalog records.

Demo users and produce are intentionally not seeded yet because password hashing and the authentication module must be implemented first. No real personal or banking data is used.

## Connection configuration

Use `.env` based on `.env.example` or an existing PostgreSQL instance:

- `DATABASE_URL`
- `POSTGRES_DB`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `POSTGRES_PORT`

Docker is optional, but currently unavailable on this machine. Once installed:

```text
docker compose up -d postgres
```

The application uses `ddl-auto=validate`; schema changes must go through Flyway.

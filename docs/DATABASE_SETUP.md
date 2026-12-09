# Database setup

PostgreSQL is managed by the project owner. This repository does not install PostgreSQL, Docker Desktop or create external projects.

## Supported connection styles

- Local PostgreSQL
- Docker PostgreSQL using `docker compose up -d postgres`
- Supabase PostgreSQL through its connection URL

Set `DATABASE_URL` (or the documented local variables), database username/password and a development-only `JWT_SECRET` outside Git. Spring profiles use Hibernate `validate`; Flyway is the schema authority.

Migrations are in `farm-backend/src/main/resources/db/migration/` and currently run V1–V6. Run them only against a development database first. Never reset a shared or production database.

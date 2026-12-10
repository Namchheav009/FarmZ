# FarmZ database setup

## Supabase PostgreSQL

The `supabase` Spring profile uses the project's session pooler on port 5432 with TLS certificate and hostname verification. It uses the `farmz` schema in the `postgres` database. This keeps FarmZ tables out of the default `public` schema. Leave `farmz` outside the Supabase Data API exposed schemas.

For local development, create or update `farm-backend/src/main/resources/config/application.properties`. Git ignores this file and Maven excludes it from the JAR. Set the JDBC URL, the session pooler username, and the path to the Supabase CA certificate in that file. Use forward slashes in Windows certificate paths. Use the matching environment variables for a deployed service. [Supabase connection instructions](https://supabase.com/docs/guides/database/connecting-to-postgres)

```properties
# Application
spring.profiles.default=supabase

# Authentication and browser access
agrilink.jwt.secret=${JWT_SECRET}
agrilink.jwt.expiration-minutes=${JWT_EXPIRATION_MINUTES:120}
FARMZ_ALLOWED_ORIGINS=http://localhost:5173,http://localhost:8081

#---
# Supabase PostgreSQL
spring.config.activate.on-profile=supabase
spring.datasource.url=${SUPABASE_DB_URL:jdbc:postgresql://your-session-pooler-host:5432/postgres?sslmode=verify-full&currentSchema=farmz,public}
spring.datasource.username=${SUPABASE_DB_USERNAME:postgres.your-project-ref}
spring.datasource.password=${POSTGRES_PASSWORD}
spring.datasource.hikari.data-source-properties.sslrootcert=${SUPABASE_DB_SSL_ROOT_CERT:C:/path/to/downloaded-supabase-ca.crt}
```

Supply the PostgreSQL password and a unique JWT signing secret of at least 32 characters through the launch environment.

```powershell
$env:POSTGRES_PASSWORD = [Net.NetworkCredential]::new('', (Read-Host 'Supabase database password' -AsSecureString)).Password
$env:JWT_SECRET = [Net.NetworkCredential]::new('', (Read-Host 'FarmZ JWT secret' -AsSecureString)).Password
Set-Location D:\a\Farm\farm-backend
mvn spring-boot:run "-Dspring-boot.run.profiles=supabase"
```

Starting this profile runs Flyway against `farmz` and then validates the schema.

The personal-details update requires Flyway V10. If the launch environment still has `SPRING_FLYWAY_ENABLED=false` from the earlier read-only verification, remove that override before restarting the updated backend against the intended development database.

## Local PostgreSQL

In local PostgreSQL, create a database owned by a dedicated login role with privileges to run Flyway in that database. Use `farmz_db` for a fresh setup. Keep the existing name and migration history when connecting an existing installation.

Set these variables in the PowerShell session that starts FarmZ API. Supply `POSTGRES_PASSWORD` and a unique development `JWT_SECRET` through your local secret mechanism. Spring Boot reads the shell environment, so load those values there before launching the API.

```powershell
$env:POSTGRES_DB = 'farmz_db'
$env:POSTGRES_PORT = '5432'
$env:POSTGRES_USER = '<your PostgreSQL login>'
$env:DATABASE_URL = "jdbc:postgresql://localhost:${env:POSTGRES_PORT}/${env:POSTGRES_DB}"
Set-Location D:\a\Farm\farm-backend
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

Use Java 21 and installed Maven. Invoke its `mvn.cmd` by full path if Maven is absent from PATH. Startup applies Flyway V1–V10 and then validates the schema with Hibernate. Swagger UI is at `http://localhost:8080/api/v1/swagger-ui.html`.

The default web origins are `http://localhost:5173` for FarmZ Admin and `http://localhost:8081` for FarmZ Mobile. Set `FARMZ_ALLOWED_ORIGINS` to a comma-separated list when using other origins. Android Emulator uses `http://10.0.2.2:8080/api/v1`.

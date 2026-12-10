# FarmZ API

The source under `src/main/java/com/agrilink` is organized by feature. Start in the feature folder, then follow the role of the class.

| Package | Contents |
| --- | --- |
| `<feature>.api` | REST controllers and request and response records |
| `<feature>.service` | Use cases, transaction boundaries, authorization checks and workflow coordination |
| `<feature>.domain` | JPA entities, state transitions and enums |
| `<feature>.repository` | Spring Data repositories and queries |
| `payment.provider` | TEST payment provider contract and simulator |
| `config`, `security`, `storage`, `common.error` | Shared configuration, authentication, file storage and API error handling |

Features include authentication and accounts, catalog, products, orders and delivery, payments, profiles, issue reports, dashboards, and administration. Small features use only the packages they need.

`src/main/resources/config` holds the Spring profile configuration and the ignored local `application.properties`. Flyway reads versioned migrations from `src/main/resources/db/migration`. `src/test` holds the Spring integration suite and its H2 configuration.

Run the tests from this directory with Java 21 and installed Maven.

```powershell
mvn clean test
```

[Database and startup instructions](../docs/DATABASE_SETUP.md)

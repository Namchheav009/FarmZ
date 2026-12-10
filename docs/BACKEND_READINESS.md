# FarmZ API readiness

Installed Maven compiled FarmZ API and passed two Spring Boot tests using Java 21 and H2. The integration suite exercised authentication, stock and order transitions, the trusted TEST payment workflow and farmer sales totals.

Owner-managed PostgreSQL startup, Flyway V1–V9, schema validation and the live HTTP workflow remain pending. Listing responses currently omit a displayable image URL. See [database setup](DATABASE_SETUP.md) and [verification results](VERIFICATION_REPORT.md).

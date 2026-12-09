# Backend handover

## Implemented modules

- Authentication: registration, login, BCrypt password hashing, JWT access tokens, hashed rotating refresh tokens and logout revocation.
- Security: bearer authentication, role checks, CORS and global validation errors.
- Catalog mappings: categories and units with active flags and Flyway seed records.
- Listings: farmer-owned create/update/close, authenticated browse, search and pagination.
- Orders: buyer request, one-farmer order, farmer acceptance/decline, eligible cancellation, pessimistic stock reservation and ownership checks.
- Delivery: persistent separate farmer/buyer confirmations and BigDecimal final totals after both agree.
- Payments: TEST-only reporting and restricted trusted verification with duplicate-reference prevention, history and safe response DTOs.

## Main endpoints

```text
POST /api/v1/auth/register
POST /api/v1/auth/login
POST /api/v1/auth/refresh
POST /api/v1/auth/logout
GET  /api/v1/listings
GET  /api/v1/listings/{id}
POST /api/v1/listings
PATCH /api/v1/listings/{id}
POST /api/v1/listings/{id}/close
POST /api/v1/orders
GET  /api/v1/orders
GET  /api/v1/orders/{id}
GET  /api/v1/orders/{id}/history
POST /api/v1/orders/{id}/accept
POST /api/v1/orders/{id}/decline
POST /api/v1/orders/{id}/delivery/confirm
GET  /api/v1/orders/{id}/payment-instructions
POST /api/v1/orders/{id}/payments/report
POST /api/v1/orders/{id}/payments/{paymentId}/verify
```

## Environment variables

See `.env.example`. Backend uses `DATABASE_URL`, `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_PORT`, `JWT_SECRET`, `JWT_EXPIRATION_MINUTES` and `API_PORT`. Production profile requires explicit `DATABASE_URL`, `DATABASE_USERNAME`, `DATABASE_PASSWORD` and `JWT_SECRET`.

## Database

Flyway migrations are under `farm-backend/src/main/resources/db/migration/`. V1 creates the original 15 tables, V2 seeds catalog data, V3 adds status checks, and V4 adds refresh tokens, profile-image metadata and catalog active flags. Do not edit migrations already applied to a shared database; add a new version.

Docker is not currently available in the recorded environment. When installed:

```powershell
docker compose up -d postgres
cd farm-backend
.\mvnw.cmd test
.\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=dev
```

## Verification status

Flutter analysis and tests passed earlier. Backend Maven execution, PostgreSQL connectivity, Flyway execution and REST endpoint testing remain unverified because the environment safety classifier blocked Maven dependency execution and Docker is unavailable. No backend test pass is claimed.

## Known limitations before frontend integration

- Profile APIs and image storage are not implemented.
- Category/unit admin CRUD is not implemented.
- Product category/location/price filters are incomplete.
- Order cancellation, status history and reports are incomplete.
- Sales dashboard APIs are not implemented.
- Payment provider interface and expiration job are not implemented.
- Swagger annotations/examples and a Postman collection remain to be added.
- The frontend should treat all payment instructions and receipts as TEST ONLY.

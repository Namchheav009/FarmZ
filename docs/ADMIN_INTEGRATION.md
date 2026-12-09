# Admin integration guide

## Authentication

Use a provisioned ADMIN account only. Public registration rejects the `ADMIN` role. Store the access and refresh tokens securely during local development and never commit them.

```text
POST /api/v1/auth/login
POST /api/v1/auth/refresh
POST /api/v1/auth/logout
```

## Management endpoints

Catalog:

```text
GET   /api/v1/catalog/categories
POST  /api/v1/catalog/categories
PATCH /api/v1/catalog/categories/{id}
POST  /api/v1/catalog/categories/{id}/active?value=true|false
GET   /api/v1/catalog/units
POST  /api/v1/catalog/units
PATCH /api/v1/catalog/units/{id}
POST  /api/v1/catalog/units/{id}/active?value=true|false
```

Payment review:

```text
POST /api/v1/orders/{orderId}/payments/{paymentId}/verify
```

Verification must use trusted TEST simulator values. A buyer report is not proof of payment.

## Not yet available

Admin dashboard statistics, user management, listing moderation, order monitoring and issue-report management are planned but not implemented in the current backend.

## Pagination and errors

Listings use Spring Page JSON fields: `content`, `number`, `size`, `totalElements`, and `totalPages`. API errors contain `timestamp`, `status`, and `message`.

## Local API

```text
http://localhost:8080/api/v1
```

Swagger UI is configured at `/swagger-ui.html`, but it remains unverified until the backend can be built and started.

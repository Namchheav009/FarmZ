# Flutter integration guide

## Base URL

- Android emulator: `http://10.0.2.2:8080/api/v1`
- Web/local desktop: `http://localhost:8080/api/v1`
- Configure through the app environment; never embed production secrets.

## Authentication

1. `POST /auth/register` with `email`, `password`, and `role` (`FARMER` or `BUYER`).
2. `POST /auth/login` returns `accessToken` and `refreshToken`.
3. Send `Authorization: Bearer <accessToken>` on protected requests.
4. On a 401, call `POST /auth/refresh` with the refresh token. Replace both stored tokens.
5. Call `POST /auth/logout` when signing out and clear local tokens.

## Farmer flow

- `GET/PATCH /users/me`
- `GET/PATCH /farmers/me` — planned profile endpoint
- `GET /listings`
- `POST/PATCH /listings`
- `POST /listings/{id}/close`
- `GET /orders`
- `POST /orders/{id}/accept` or `/decline`
- `POST /orders/{id}/delivery/confirm`
- `GET /farmers/dashboard` — planned reporting endpoint

## Buyer flow

- `GET /catalog/categories`
- `GET /catalog/units`
- `GET /listings?q=...&page=0&size=20`
- `POST /orders` with `productId` and positive `quantity`
- `GET /orders/{id}`
- Confirm delivery with the same delivered quantity as the farmer.
- `GET /orders/{id}/payment-instructions` — TEST ONLY.
- `POST /orders/{id}/payments/report` — remains `REPORTED` until admin verification.

## Pagination and errors

Listing responses are Spring Page JSON. Treat `content`, `number`, `size`, `totalElements` and `totalPages` as the pagination fields. Error responses contain `timestamp`, `status` and `message`; do not display internal exception details as trusted user content.

## Images

Image upload endpoints are not implemented yet. Do not send Supabase service-role credentials from Flutter.

## Payment safety

All current payment instructions and receipts are simulated TEST records. Never represent them as real settlement or generate a production-payable QR code.

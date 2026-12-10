# FarmZ API contract

Order list and detail responses include `paymentStatus`. It becomes `PENDING` after mutual confirmation, then reflects the stored TEST payment record. The simulator derives trusted evidence from the order-generated instructions.

`GET /listings/mine` lists the authenticated farmer's own active and closed listings.

Prefix: `/api/v1`. JSON over HTTPS in deployed environments. JWT bearer authentication is required except registration and login.

Registration and personal-details updates accept `fullName` (required, nonblank, up to 120 characters), `dateOfBirth` (optional ISO date, `YYYY-MM-DD`, no future dates), and `sex` (optional `FEMALE`, `MALE`, or `INTERSEX`). Send null to clear optional values in a personal-details update. Only `/users/me` and the owner's personal-details update response return the optional fields. Legacy accounts can supply their name from Profile.

| Method | Endpoint | Access | Purpose |
|---|---|---|---|
| POST | `/auth/register` | Public | Register a farmer or buyer with a required full name |
| POST | `/auth/login` | Public | Issue JWT |
| POST | `/auth/refresh` | Public with refresh token | Rotate refresh token and issue access token |
| POST | `/auth/logout` | Public with refresh token | Revoke refresh token |
| GET | `/users/me` | Account owner | Read account and personal details |
| PUT | `/users/me/personal-details` | Account owner | Save required name and optional birth date and sex |
| POST | `/orders/{id}/cancel` | Order party | Cancel eligible order and release reserved stock |
| GET | `/listings` | Authenticated | Browse and filter |
| GET | `/listings/{id}` | Authenticated | Read listing |
| POST | `/listings` | Farmer | Create own listing |
| PATCH | `/listings/{id}` | Owner/admin | Edit listing |
| POST | `/listings/{id}/close` | Owner/admin | Close listing |
| POST | `/orders` | Buyer | Request an order |
| GET | `/orders` | Authenticated | Own order history |
| GET | `/orders/{id}` | Parties/admin | Authorized detail |
| POST | `/orders/{id}/accept` | Farmer owner | Accept and reserve stock |
| POST | `/orders/{id}/decline` | Farmer owner | Decline request |
| POST | `/orders/{id}/delivery/confirm` | Order party | Confirm quantities |
| GET | `/orders/{id}/payment-instructions` | Order buyer | Labelled TEST instructions |
| POST | `/orders/{id}/payments/report` | Order buyer | Report reference as REPORTED |
| POST | `/orders/{id}/payments/{paymentId}/verify` | Admin | Restricted trusted TEST verifier |
| GET | `/profiles/farmer/{userId}` | Authenticated | Read public farmer profile |
| PUT | `/profiles/farmer` | Farmer | Create/update own farmer profile |
| GET | `/profiles/buyer/{userId}` | Authenticated | Read buyer profile |
| PUT | `/profiles/buyer` | Buyer | Create/update own buyer profile |
| GET | `/listings/{id}/images` | Authenticated | List product image metadata |
| POST | `/listings/{id}/images` | Farmer owner | Upload product image metadata/storage object |
| POST | `/listings/{id}/images/{imageId}/primary` | Farmer owner | Select primary image |
| DELETE | `/listings/{id}/images/{imageId}` | Farmer owner | Delete product image |
| GET | `/admin/dashboard` | Admin | Dashboard statistics and order status counts |
| GET | `/admin/users` | Admin | List users as safe DTOs |
| PATCH | `/admin/users/{id}/status` | Admin | Activate/deactivate non-admin account |
| GET | `/admin/listings` | Admin | List listings for moderation |
| PATCH | `/admin/listings/{id}/status` | Admin | Activate/close listing |
| GET | `/farmer/sales` | Farmer | Verified sales, outstanding amounts and recent transactions |
| POST | `/reports` | Authenticated | Submit an issue report |
| GET | `/admin/reports` | Admin | Review issue reports |
| PATCH | `/admin/reports/{id}` | Admin | Resolve/update issue with administrator note |
| GET | `/admin/orders` | Admin | Monitor order snapshots |
| GET | `/admin/orders/{orderId}` | Admin | Read an order snapshot |
| GET | `/admin/orders/{orderId}/history` | Admin | Read order status history |
| GET | `/admin/orders/deliveries` | Admin | Monitor delivery confirmations |
| GET | `/admin/deliveries` | Admin | Legacy alias for delivery monitoring |
| GET | `/admin/payments` | Admin | Monitor TEST payment reports |
| GET | `/admin/payments/{paymentId}` | Admin | Read a payment snapshot |
| GET | `/admin/payments/verifications` | Admin | Read verification audit records |
| POST | `/admin/payments/{paymentId}/verify?trustedReference=...` | Admin | Verify against provider's trusted transaction store only |
| POST | `/orders/{orderId}/payments/{paymentId}/simulate-trusted-test-transaction` | Admin | Create a simulated trusted TEST transaction; never real money |

Clients cannot set payment verification status or final amount. The backend recalculates final totals from mutually confirmed delivered quantities using fixed precision. A buyer-reported reference is untrusted input: verification succeeds only when the configured provider returns a matching trusted transaction with the same reference, amount, and currency.

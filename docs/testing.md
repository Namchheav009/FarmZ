# Testing plan and evidence

## Backend test files and execution status

The existing Spring Boot context test remains present, and the backend features are structured for unit/integration tests. Maven Wrapper execution was attempted during this increment but was blocked by the environment safety classifier before dependencies could be resolved. No backend test pass is claimed.

Run manually from PowerShell when permitted:

```powershell
cd D:\a\Farm\farm-backend
.\mvnw.cmd test
```



## Authorization

- Farmer cannot edit another farmer's listing.
- Unrelated users cannot read an order.
- Buyer cannot verify a payment.
- Admin-only endpoints reject non-admin users.

## Orders and delivery

- Filter listings by product, location and availability.
- Reject insufficient accepted stock atomically.
- Preserve agreed unit price, unit and currency snapshots.
- Require both parties to confirm matching delivered quantities.
- Reset confirmations when quantities change.
- Calculate final amount with fixed precision.

## Payments

- PENDING, REPORTED and VERIFIED states.
- Mismatched amount, currency, order and reference.
- Duplicate reference and duplicate verification.
- Concurrent submissions and retry/idempotency behavior.
- Verified-only sales and outstanding totals.

## Usability

- Khmer labels and optional English.
- Small Android layout, large touch targets and non-color-only statuses.
- Loading, empty and error states.

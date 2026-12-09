# Screen map and roles

## Shared

Splash → onboarding → language selection → sign in/register → role-aware home → profile/settings/help.

## Farmer

Dashboard → my listings → create/edit/close listing → incoming orders → order detail → delivery confirmation → payment status → sales/outstanding summary.

## Buyer

Marketplace → search/filter by product/location/availability → product detail → order request → my orders → order detail → delivered quantity review → labelled TEST payment instructions → report reference/status/receipt.

## Administrator

Dashboard → users → categories/units → listings → orders → payment review → issue reports.

## Role matrix

| Capability | Farmer | Buyer | Admin |
|---|---:|---:|---:|
| Browse listings | Yes | Yes | Yes |
| Manage own listings | Yes | No | Yes |
| Request order | No | Yes | Yes/support |
| Accept/decline own incoming order | Yes | No | Yes/support |
| Confirm delivery | Own order | Own order | View/support |
| Report payment | No | Own order | No |
| Verify test payment | No | No | Restricted |
| Review reports | No | No | Yes |
| View sales totals | Own verified sales | Own orders | Authorized aggregate |

## Use cases

1. Register and sign in with role-specific access.
2. Farmer publishes available produce.
3. Buyer discovers and requests produce.
4. Farmer accepts or declines with agreed terms.
5. Both parties confirm delivered quantities.
6. Backend locks final amount and provides TEST payment instructions.
7. Buyer reports a reference; restricted verifier checks trusted simulator data.
8. Farmer sees verified sales and outstanding amounts.
9. Admin reviews reported issues.

# Demo guide

## Mobile demo mode

1. Run `cd farm-mobile; flutter run -d chrome`.
2. The buyer marketplace opens by default.
3. Use the drawer to switch between buyer and farmer roles.
4. Browse demo produce, orders and sales cards.
5. All values are sample data and are not connected to PostgreSQL.

## Admin demo mode

1. Install dependencies in `farm-admin` when npm execution is permitted.
2. Run `npm run dev`.
3. Use the sidebar to view the dashboard and demo management sections.
4. Treat payment values as TEST data only.

## Live workflow

Registration → login → listing → search → order → accept → mutual delivery confirmation → TEST payment report → restricted trusted verification → completed order. This workflow is documented in the API contract but is not runtime-verified in the current environment.

# FarmZ Mobile screen map

FarmZ appears in launch and authentication screens, the DEMO drawer, and About in Profile. LIVE registration supports buyer and farmer accounts.

## Shared

Splash → LIVE login or registration → role-aware navigation → profile and About FarmZ. DEMO opens in the marketplace with role selection in the drawer.

## Farmer navigation

Home → Products → Orders → Sales → Profile.

Core farmer screens: dashboard, listing management, create/edit produce, order detail, delivery confirmation, payment status, sales and outstanding payments.

## Buyer navigation

Marketplace → Search → Orders → Profile.

Core buyer screens: marketplace, filters, product detail, farmer information, order request, delivery confirmation, TEST payment instructions, payment report and purchase history.

The Flutter build uses local DEMO data or the configured LIVE API. LIVE role navigation follows the role returned at authentication.

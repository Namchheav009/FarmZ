# Decisions and assumptions

## D-001 — Proposal scope authority

**Date:** 2026-12-09  
**Decision:** The Farm Marketplace Project Proposal is the scope authority. The blueprint is treated as an implementation recommendation and clarification source.  
**Reason:** The supplied master prompt explicitly requires this hierarchy.

## D-002 — KHQR is test-only

**Date:** 2026-12-09  
**Decision:** Implement only a labelled simulator/test adapter. Buyer reports remain `REPORTED`; verification requires a trusted test record matching order, final amount, currency and unique reference.  
**Reason:** Production payment integration is outside the proposal baseline.

## D-003 — Toolchain blockers

**Date:** 2026-12-09  
**Decision:** Record missing Maven/Gradle and Docker instead of claiming backend builds, migrations or PostgreSQL startup.  
**Reason:** Those tools were not available in the workspace inspection.

## D-004 — Schema baseline

**Date:** 2026-12-09  
**Decision:** Start from the blueprint's 15 core tables. Any normalization or audit-table additions must be documented here before implementation.

## D-005 — Pilot boundaries

**Date:** 2026-12-09  
**Decision:** Keep one farmer per order, one pilot community, one produce category and one buyer group in the baseline. Community, crop and participants remain to be confirmed by the project team.

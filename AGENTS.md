# AgriLink contributor guide

## Principles

- Treat `Farm_Marketplace_Project_Proposal.docx` as the scope authority.
- Keep all simulated payment behavior explicitly labelled TEST.
- Never embed credentials. Use `.env.example`; keep local secrets ignored.
- Business rules belong in the backend, not only in client validation.
- Preserve existing work and avoid destructive commands.
- Record assumptions and conflicts in `docs/decisions.md`.
- Do not claim tests, migrations, or deployments that were not actually run.

## Required checks

- Backend: Maven/Gradle tests and integration tests once the toolchain is installed.
- Mobile: `flutter analyze` and `flutter test`.
- Admin: `npm run lint` and `npm run build`.
- Update `docs/implementation-checklist.md` with real outcomes.

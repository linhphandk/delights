# Supabase for auth, database, and storage

Phase 1 uses Supabase for all three infrastructure capabilities: Auth (Creator accounts, email + password, built-in reset emails), Postgres (the KitStore), and Storage (content-sample images). The web framework remains a separate, later decision; this ADR concerns the platform under it.

The testability concern (auth/DB hard to run locally and in CI) was weighed against the in-process library alternative (Better Auth + plain Postgres) and decided as follows: Supabase's local stack runs offline via Docker (`supabase start`) and boots the same way in CI, which is good enough — and it removes all auth code from our ownership, including password reset email delivery, which the library alternative would have dragged a Phase-1 email capability in for.

## Considered Options

- In-process auth library + plain Postgres (rejected: fastest CI, but we own the auth failure modes and need an email capability in Phase 1)
- Hand-rolled auth (rejected: ASVS/NIST checklist becomes our manual work, permanently)

## Consequences

- Auth behavior in CI is a replica (local auth engine), not the hosted service — hosted-only behaviors aren't E2E-covered.
- CI requires Docker and pays ~1–2 min stack startup per job.
- KitStore and MediaStorage adapters bind to Supabase APIs; swapping vendors later means rewriting adapters, which is exactly what the ports exist to contain.

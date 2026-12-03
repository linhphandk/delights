# Supabase for auth, database, and storage

Supabase provides all three infrastructure capabilities: Auth (Creator accounts, email + password, built-in reset emails), Postgres (the KitStore), and Storage (content-sample images). One vendor, one dashboard, one free tier; the web framework remains a separate, later decision.

The local/CI testability concern was resolved in favor of this choice: `supabase start` runs the whole stack offline in Docker and boots the same way in CI, which is acceptable overhead.

## Considered Options

- Supabase for auth only, plain Postgres + S3-compatible storage elsewhere (ADR 0007, rejected: three vendor relationships where one suffices at this stage)
- In-process auth library + plain Postgres (rejected: we own the auth failure modes and need a Phase-1 email capability for reset mails)
- Hand-rolled auth (rejected: the ASVS/NIST checklist becomes permanent manual work)

## Consequences

- Local auth in CI is a replica (local auth engine), not the hosted service — hosted-only behaviors aren't E2E-covered.
- CI requires Docker and pays ~1–2 min stack startup per job.
- KitStore and MediaStorage adapters bind to Supabase APIs; swapping vendors later means rewriting adapters — exactly what the ports exist to contain.

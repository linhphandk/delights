# Supabase for auth only

Supabase provides exactly one infrastructure capability: Auth (Creator accounts, email + password, built-in reset emails). The database and image storage are deliberately NOT Supabase — they are separate decisions, made at vendor-selection time, behind the existing KitStore and MediaStorage ports.

Using the full Supabase platform (Postgres + Storage included) was considered and rejected: the dependency surface stays smaller, the database becomes a plain managed Postgres (the simplest possible CI story — a standard service container, no local platform stack to boot), and image storage becomes any S3-compatible bucket, for which the MediaStorage port already allows a local adapter in CI.

## Considered Options

- Full Supabase platform — auth, Postgres, Storage (rejected: larger lock-in than needed)
- In-process auth library + plain Postgres (rejected: we own the auth failure modes and need a Phase-1 email capability for reset mails)
- Hand-rolled auth (rejected: ASVS/NIST checklist becomes permanent manual work)

## Consequences

- Two additional vendor choices now exist: Postgres hosting and image storage. The ports contain both.
- Local/CI testing of auth still uses Supabase's local stack (or hosted auth in CI); Postgres and storage tests run on plain containers/fakes — the lightest possible CI.
- Supabase user IDs are the ownership identity on kits; the auth provider remains at the inbound edge, user ID passed inward.

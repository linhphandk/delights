# The scouting tracker is a Postgres table on the existing instance

ADR 0018 invested in a standalone repo on the Delights stack to bank the Meta OAuth + Business Discovery learning before Phase 2, and ADR 0017 pinned vetting to that same official-API check. The founder reversed both halves of the tooling: **no app, and no Meta API calls in the POC.** Sourcing is hand-dug hashtag/location finds plus **Heepsy free-tier exports** (500/month, Denmark + follower filters), and the export already carries each handle's follower count, so the 1k–50k vetting band rides the import. The records live in **Postgres, on the VM's existing instance** — a dedicated `scouting` database beside `delights` and `keycloak`, operated with psql. The schema, views, and a one-page cheat-sheet are checked into `deploy/scouting/` and applied by hand.

Why Postgres: it is already running, inside our custody (the GDPR stance keeps its surface), covered by the same `pg_dumpall` as the rest of the stack, and the founder reads and writes SQL faster than a new tool can be learned. The state machine is a CHECK constraint, the band is a view, per-state counts are a view, a deletion request is one `DELETE` — and retiring the whole POC is one `DROP DATABASE`.

## Considered Options

- The standalone Delights-stack tracker (ADR 0018 — **superseded**: the founder prefers the tool already running to a new codebase; the Meta learning returns in Phase 2, where verified stats are a product requirement)
- An open-source CRM or an Airtable clone, self-hosted (rejected: ~200 rows, one user, one pipeline — machinery or a new container for a job SQL already does)
- Business Discovery vetting inside the POC (rejected for now: Heepsy's export already supplies the counts, so the Meta developer-app detour leaves the pre-DM path; ADR 0017's manual-sourcing half stands)

## Consequences

- Nothing new to deploy or maintain — one database on an instance that already runs; the POC's only engineering blockers are the waitlist backend and the landing-page honesty PR.
- Vetting accuracy is Heepsy's, not ours — acceptable for choosing DM targets; it changes nothing about the kits themselves, which stay self-reported (ADR 0004).
- The CHECK constraint catches state typos, not ordering: an illegal jump (say `found` → `waitlisted`) is possible, and the founder's discipline is the state machine. If psql grates mid-campaign, a minimal UI is a later slice on the same data model — the schema is the durable part.
- Phase 2 loses nothing: the Meta OAuth + Business Discovery path is still built once, where it ships in product.
- Heepsy's free cap (500 exports/month) is generous against a 200-DM campaign; paid tiers remain excluded.

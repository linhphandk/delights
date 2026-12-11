# The scouting tracker is a standalone repo on the Delights stack

The waitlist POC's scouting tracker (paste handles, vet follower counts via Business Discovery, track pipeline states) is a single-user internal tool, yet it is built as its own repository on the full Delights stack (Rust/Diesel/axum backend, React SPA) rather than the fastest available tool. This is deliberate over-investment: building the Meta developer-app flow and Business Discovery integration here rehearses the verified-stats import Phase 2 requires (ADR 0004's upgrade path), and learning transfer is an explicit goal of the project.

## Superseded

ADR 0020 reverses this decision: the POC's scouting tracker is one Postgres table on the VM's existing instance, operated with psql — no repo, no app, no Meta API calls. The Meta OAuth + Business Discovery learning this ADR set out to bank moves to Phase 2, where it is a product requirement rather than a rehearsal.

## Considered Options

- **A single-file app or spreadsheet** — faster, rejected because it banks none of the Meta API learning Phase 2 needs.
- **Building it inside the Delights repos** — rejected: it is a private internal tool, never product code, and must not ship in the deployed product.

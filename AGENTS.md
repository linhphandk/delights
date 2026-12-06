# Delights

Free Danish media kit builder for nano/micro creators. Phase 1 spec: `docs/specs/phase-1-media-kit.md`. Domain terms: `GLOSSARY.md`. Decisions: `docs/adr/`. Learning plan: `LEARNING.md`.

## Agent skills

### Issue tracker

Issues live in Linear — team `outcast`, project "Delights — Phase 1: Media Kit tool" (`P-OUT-6`), referenced as `OUT-<number>`. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical triage roles with their default label strings (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` at the repo root, ADRs in `docs/adr/`. See `docs/agents/domain.md`.

### Architecture

Hexagonal (ports and adapters): domain rules stay in the core, free of Diesel, axum, and other IO types; infrastructure sits behind driven ports implemented by adapters. Call the `hexagonal-architecture` skill when designing or changing a module boundary.

### Frontend

Only `frontend/src/pages/` call the API: pages own queries, mutations, and error-code mapping. `frontend/src/components/` are presentational — data and callbacks arrive as props, no API client imports.

### Pull requests

Small PRs: one reviewable slice each. A ticket spanning backend + frontend + orchestration opens separate PRs per repo, merged in dependency order. Within a repo, split rule-first slices (domain core, ports, migrations) from wiring slices (adapters, auth, routes) when the diff grows past one sitting; stack the wiring PR on the rules PR and retarget it after merge. Independent capabilities never share a slice: authentication is its own PR, not part of a feature's wiring.

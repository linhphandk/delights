# Backend and frontend live in their own repositories, wired into delights as submodules

The `delights` repository remains the project home — specs, ADRs, glossary, and the cross-cutting orchestration (docker-compose, CI, deploy) — and contains two git submodules: `backend/` pointing at the **delights-back** GitHub repository (Rust API, ADR 0011's `noshi-back` conventions) and `frontend/` pointing at **delights-front** (React SPA, `noshi-front` conventions). The repo names follow the founder's existing pattern: `noshi-back`/`noshi-front`, `cream-back`/`cream-front`.

Each sub-repository carries a **pre-commit hook** gating its own checks before every commit:

- `delights-back` — the Rust gates: `cargo fmt --check`, `cargo clippy`, `cargo test`
- `delights-front` — the Node gates: format/lint (husky + lint-staged, per the noshi-front conventions), type-check, tests

Why: the founder wants each app versioned, CI'd, and hook-gated independently, while one public project home pins the exact commits of both that deploy together.

## Considered Options

- One monorepo with `backend/` and `frontend/` folders (rejected: the founder wants separate repositories)
- Three fully independent repos without submodules (rejected: no single place pins what deploys; a clean checkout would not stand up without assembling pieces by hand)

## Consequences

- Cloning delights requires `git clone --recurse-submodules` (or `git submodule update --init` after a plain clone); CI and deploy scripts do this automatically.
- The spec's "one docker-compose" becomes an orchestration file in the main repo that builds and boots `backend/` and `frontend/`; the deploy ticket (08) pins deployments by bumping submodule pointers in delights.
- Releasing an app version is a visible commit in delights — deploy history reads in one place.
- The pre-commit gates mirror what CI runs in each sub-repo, so a commit that passes locally is rarely a CI surprise.

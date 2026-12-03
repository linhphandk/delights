# 03: Handle allocation (human-core, Rust)

**What to build:** A Creator can choose their public handle; the platform normalizes it (lowercase, single dashes, æ→ae, ø→oe, å→aa), rejects reserved words and malformed input, enforces first-come-first-served uniqueness, and shows an immediate, Danish error on collision.

**You build:** The normalization and validation rules as pure Rust functions **with their unit tests, first, by hand** — this is your Rust sandbox: strings, `match`, `Result`, iterators, no database, no framework. The agent tutors, reviews, and finishes.

**Agent builds:** The endpoint wiring, the database uniqueness constraint, the transactional allocation (two simultaneous signups can't both take a handle), availability checking, and error responses.

**Blocked by:** 02 — Signup → empty kit.

**Status:** ready-for-agent

- [ ] Normalization rules are pure functions with unit tests covering æøå, casing, separators, and reserved words (seam 2)
- [ ] Two Creators cannot take the same handle, even signing up simultaneously
- [ ] `sofie hartmann` → `sofie-hartmann`; `Søñja` → `soenja`-style transliterations behave predictably and are test-pinned
- [ ] Collision and reserved-word errors are shown in Danish in the UI
- [ ] A taken handle shows an immediate error; the Creator can pick another without losing form state

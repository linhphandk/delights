# Phase 1 — Media Kit tool (MVP)

Triage: `ready-for-agent`

## Problem Statement

Danish nano and micro Creators have no simple, professional way to present themselves to Brands. International platforms are enterprise-priced and English-only; today a Creator's "media kit" is a PDF made in Canva that goes stale the moment their follower count changes. Meanwhile, Brands have nowhere to browse Danish Creators at all. Phase 1 solves only the Creator's problem — Phase 2 (Brands, Listings, subscriptions) exists in the ADRs but is deliberately out of scope here.

## Solution

A free, English-by-default single-page web app (ADR 0019) where a Creator signs up with email and password, builds one Media Kit — Instagram and TikTok sections with handles, self-reported stats, audience demographics, content samples (image upload plus link to the original post), and an optional per-deliverable price list in DKK — and shares it at a memorable, handle-based public URL (`/media-kit/<handle>`). The kit exposes no email; contact happens through links to the Creator's public social profiles. The SPA talks to a Rust API backend through a typed client generated from its OpenAPI contract; authentication is Keycloak (self-hosted), the KitStore is Postgres behind the backend, and content-sample images are stored by the backend — all deployed together in one docker-compose.

## User Stories

1. As a Creator, I want to sign up with email and password, so that I own my Media Kit and no one else can edit it.
2. As a Creator, I want to verify my email address by clicking a link, so that fake signups can't publish kits.
3. As a Creator, I want to log in and log out, so that my kit is protected.
4. As a Creator, I want to request a password reset by email, so that I can regain access if I forget it.
5. As a Creator, I want an empty Media Kit created automatically on signup, so that I can start filling it immediately with no setup step.
6. As a Creator, I want to edit my kit as a draft, so that the public never sees a half-finished kit.
7. As a Creator, I want to publish my kit when it is ready, so that my public link starts working.
8. As a Creator, I want to unpublish my kit, so that I can take a break without deleting anything.
9. As a Creator, I want one kit with Instagram and TikTok as sections inside it, so that I only maintain one shareable link.
10. As a Creator, I want to add my Instagram and TikTok handles with links, so that Brands can find my accounts.
11. As a Creator, I want to enter my follower count and engagement rate per platform, so that Brands can judge my reach.
12. As a Creator, I want to enter audience demographics (age ranges, gender split, top countries), so that Brands can judge audience fit.
13. As a Creator, I want to upload images as content samples, so that Brands see my content style without leaving my kit.
14. As a Creator, I want to attach a link to the original post for each content sample, so that Brands can verify the content is really mine.
15. As a Creator, I want to set a per-deliverable price list in DKK, so that Brands know what working with me costs.
16. As a Creator, I want the price list optional, so that I can publish before I have decided my rates.
17. As a Creator, I want my kit at a handle-based URL, so that the link is memorable enough to quote in a pitch.
18. As a Creator, I want Danish characters in handles handled predictably (æ, ø, å kept as written, anything outside the allowlist rejected with an immediate error), so that my handle is exactly what I chose (ADR 0014 supersedes the original transliteration rule).
19. As a Creator, I want an immediate error when my chosen handle is taken, so that I can pick another without wondering.
20. As a Creator, I want handles to be first-come-first-served, so that whoever registered a handle keeps it.
21. As a Creator, I want reserved words (login, admin, api, etc.) rejected as handles, so that the URL space stays sane.
22. As a Creator, I want my email address never shown on my public kit, so that strangers cannot scrape and spam me.
23. As a Creator, I want my kit's only contact paths to be links to my public Instagram/TikTok profiles, so that Brands reach me where my audience already is.
24. As a Brand, I want to open a kit link without an account, so that evaluating a Creator has zero friction.
25. As a visitor, I want an unknown or unpublished handle to show a clear "not found" page, so that dead links aren't confusing.
26. As a Creator, I want my session to persist between visits, so that I don't log in every time.
27. As a Creator, I want clear validation feedback (invalid email, too-short password, oversized image), so that I am never confused by a silent failure.
28. As a Creator, I want my uploaded images to persist between editing sessions, so that I never re-upload.
29. As a Creator, I want sensible caps on image count and size, so that the platform stays fast and cheap.
30. As a Creator, I want the interface in English by default, so that a Brand anywhere can read what I publish (ADR 0019); Danish strings stay available.
31. As a future user, I want all interface strings externalized, so that another locale or a language switcher is a content change, not rework.
32. As a Creator, I want my draft changes to go live when I re-publish, so that my kit stays current without a rebuild.

## Implementation Decisions

- **Client-rendered React SPA** for everything, including public kit pages (ADR 0009 — known SEO cost accepted for MVP). Toolchain per the founder's `noshi-front` conventions (ADR 0011): Vite, TypeScript, Tailwind 4, TanStack Query, react-hook-form, Radix Themes, Vitest, Playwright, husky.
- **Rust API backend** per the `noshi-back` conventions (ADR 0011): Diesel ORM, SQL migrations, Docker, OpenAPI served at `/api-docs`. The SPA consumes it through an **orval-generated typed client** — contract-first, the contract is checked into the repo.
- **Authentication via Keycloak** (ADR 0012), self-hosted in the backend's docker-compose: the SPA runs the OIDC Authorization Code flow with PKCE; the backend verifies JWTs via Keycloak's published keys. Email verification and password reset are Keycloak features over SMTP. Keycloak's password policy is configured to NIST SP 800-63B-4 / OWASP ASVS 5.0.0 V6. The policy is `length(15)` with `notUsername`/`notEmail` and no composition rules or forced rotation; breached-password screening is deferred past Phase 1 (Keycloak has no built-in HIBP check — a provider is its own slice).
- **Publishing is gated on a verified email address** — the backend checks the verified-email claim on the token. Drafting is allowed unverified; the public link only works after verification. *(Default chosen by the agent during spec-writing; veto-able by the founder.)*
- **One kit per Account**; the kit's owner reference is **optional** — unowned kits are valid rows, groundwork for ADR 0005's pre-seeded claimable profiles. No claiming flow exists in Phase 1.
- **Kit states: draft and published.** No richer workflow.
- **Handle allocation**: the founder's rule set decides validity (lowercase-only, explicit character allowlist, reserved words, length bounds — ADR 0014; the spec's original strip-and-transliterate rule was reversed there); uniqueness is enforced by a database constraint; allocation is first-come-first-served and runs transactionally in the backend so two simultaneous signups cannot both take a handle.
- **Ports**: `KitStore` (persist kit, enforce handle uniqueness) — implemented by Postgres via Diesel in the backend's compose stack; `MediaStorage` (store content-sample images) — implemented by backend-served local storage, swappable to object storage later without touching the domain.
- **No app-level email in Phase 1** — the only emails are Keycloak's (verification, password reset). Locally and in CI they are caught by **Mailpit**, an SMTP catch-all with a web inbox at `:8025`; production sends through **AWS SES** SMTP. Cost is negligible ($0.10/1,000 emails; free tier and account credits cover Phase 1). Launch tasks: request SES production access (sandbox until then, per sending region) and swap the realm's SMTP host and credentials — Keycloak's side is identical.
- **English UI by default, Danish available** (ADR 0019), with externalized strings from day one; adding a locale or a switcher must be a content change, not a code change.
- Content samples: image stored in the MediaStorage plus an optional URL of the original post; per-kit caps on count and file size.
- **Deployment**: the SPA is built by GitHub Actions and served from S3 + CloudFront; the backend is built and pushed as an image by its own repo. This repo runs the rest of the API stack (Postgres, Keycloak, temporary Mailpit) as one docker-compose on a single VM, with Caddy installed on the host terminating TLS for `api.`, `auth.` and `mail.` (ADR 0016). CI boots the compose stack for tests; the app repos deploy on green `main`, and infra changes are applied by hand with `./deploy/deploy.sh`.

## Testing Decisions

- Greenfield: this spec *is* the prior art; the two seams below establish the patterns all later features must follow.
- A good test observes external behavior only (what a user sees, or a pure function returns) — never component internals, no snapshot tests, no mocks of things we own.
- **Seam 1 — E2E, Playwright against the full compose stack** (SPA build + Rust backend + Postgres + Keycloak with an imported realm): the golden path (signup → verify → build kit → upload image → publish → open `/media-kit/<handle>` logged-out and see the kit) plus the important side paths (handle collision error, reserved handle error, unknown handle "not found", unpublished kit hidden, unverified email cannot publish).
- **Seam 2 — pure unit tests on handle normalization, in Rust**: lowercase/strip/transliterate/reserved-word rules as plain input→output assertions (æøå cases explicitly included). No database, no mocks, runs in milliseconds.
- Front-end component tests, where needed, follow the noshi-front conventions (Vitest + Testing Library + MSW against the orval client) — optional, never a substitute for the seams.
- CI boots the compose stack and runs both seams; everything runs offline, no cloud credentials in CI.

## Out of Scope

- Phase 2 entirely: Brands, Listings, Applications, subscriptions, notifications (per ADR 0003; starts on the milestone set four weeks after launch).
- The claim flow and any profile pre-seeding (ADR 0005 — blocked on legal review).
- Auto-imported stats or posts (ADR 0004 upgrade path).
- Account deletion and data export (GDPR Art. 17 — **deliberately deferred by the founder; a known legal obligation from the first user, revisit before launch is advisable**).
- App-level email sending, admin UIs, team accounts, a language switcher or persisted locale preference (English ships by default — ADR 0019), chat/messaging, any vetting.

## Further Notes

- Vocabulary follows `GLOSSARY.md` (Creator, Account, Media Kit, Nano/Micro Creator, Gifting etc.).
- Decision record: the ADR series in `docs/adr/` is binding context (ADRs 0008 and 0010 were superseded and deleted — git history holds them); this spec inherits all current ADRs.
- The spec is published as a repo file (`docs/specs/`) because no issue tracker is configured yet; it can be imported and labeled `ready-for-agent` when `/setup-matt-pocock-skills` has been run.

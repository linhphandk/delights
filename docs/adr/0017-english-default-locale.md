# English is the default locale; Danish stays available

The spec pinned Phase 1 to a Danish-language app (user story 30) and listed "English locale" as out of scope. The founder reversed the default while reviewing the deployed portal: a shared Media Kit is read by Brands wherever they are, and the marketing page is already English, so a Danish-only dashboard made the product look narrower than it is. The UI now ships in **English by default**, with the Danish strings kept and registered.

Why: the Creator is the only editor, but the artefact they publish is outbound. English is the larger addressable audience for both sides, and having two complete dictionaries now means a language switcher is a UI change, not a translation project. The strings were externalized from day one precisely so this stayed a content change.

## Considered Options

- Danish only (the spec's original rule; reversed — the audience for a published kit is not only Danish)
- Detecting the browser language automatically (rejected for now: no stored per-user preference yet, so the UI could flip between reloads and support both languages in bug reports)
- Shipping a visible switcher in Phase 1 (deferred: it needs a persisted preference, which is a ticket of its own)

## Consequences

- `src/locales/en.ts` defines `MessageKey`; `src/locales/da.ts` is typed as a full map of it, so a missing key fails the typecheck rather than rendering blank.
- `src/i18n.ts` exports a single `locale` constant (`"en"`). Switching, or adding a per-user setting later, changes that constant plus the switcher.
- Error codes from the API (`taken`, `too-long`, `bad-url`, …) keep mapping to localized strings, so backend text never reaches the UI.
- Handles still preserve æøå (ADR 0014) — the locale change does not touch the URL space.
- The spec's Danish-UI story and its "English locale out of scope" line are superseded by this decision; the externalized-strings requirement stands.

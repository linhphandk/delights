# Handles preserve Danish letters and reject instead of repairing input

The spec originally pinned handle normalization to "lowercase, strip separators to single dashes, transliterate æ→ae, ø→oe, å→aa" (user story 18). The founder reversed this while implementing the rules in ticket 03: handles are **lowercased only**, Danish letters are kept as-is (`/media-kit/håndværker` is a valid URL), and any input outside an explicit allowlist (a-z, 0-9, `-`, `_`, æ, ø, å) is **rejected with an immediate Danish error, never silently rewritten** — the Creator types exactly what they get.

Why: repaired input surprises ("I typed Anne Hygge and got anne-hygge?"), transliteration loses information the Creator deliberately chose, and rejecting malformed input keeps the URL space predictable. The allowlist is character-by-character rather than `is_alphanumeric()` because the Unicode-wide check accepts Cyrillic lookalikes (о vs o), letting an impostor register a handle that renders identically to someone else's.

## Considered Options

- Transliteration (the spec's original rule; reversed — it silently mutates the Creator's choice)
- Repair-to-dashes for spaces, underscores, dots (reversed: reject instead)
- `is_alphanumeric()` checks (rejected: Unicode lookalike impersonation)

## Consequences

- `/media-kit/<handle>` URLs may contain æøå: valid in browsers (IRI), and pasting anywhere still resolves; punycode appears only in non-browser contexts.
- The bounded `reserved` list and the length bounds (currently 1–30 chars) remain founder calls.
- A kit's handle is immutable once allocated (`already-set`); allowing changes is a future ticket's decision.

## Amendment

The public URL prefix changed from `/@` to `/media-kit/` during ticket 07 (founder's call). Handle rules are unchanged; only the prefix moved.

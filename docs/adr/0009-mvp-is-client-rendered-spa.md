# The MVP is a client-rendered React SPA

The main app — and, for the MVP, the public Media Kit pages too — is a single-page React application rendered in the browser. No server rendering anywhere at MVP.

This is a deliberate scope cut with a known cost: public kit pages are invisible to search engines and slower on first open, which weakens link-sharing (the Creator wedge) and delays the Google-discovery acquisition path that ADR 0005's claim model depends on.

## Considered Options

- React SPA + server-rendered public pages only (rejected for MVP: two rendering paths before there is evidence anyone shares links)

## Consequences

- Accept: kit links open slowly-ish for the first visitor and rank nowhere in search.
- Revisit: when the claim model (ADR 0005) or search-driven acquisition becomes the growth plan, public kit pages must gain server rendering or pre-rendering — a rendering change at the inbound edge only.

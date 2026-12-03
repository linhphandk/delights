# 07: Publish + public page

**What to build:** The complete golden path: a verified Creator flips their kit to published, and anyone — logged out, no account — opens `/@handle` and sees the full Media Kit: stats, demographics, content samples, prices, and links to the Creator's public profiles (never their email). Unknown handles and unpublished kits show a clear Danish "not found".

**You build:** The publish gate — the rule that a kit becomes publicly visible only when its owner's token carries a verified email and the kit is in the published state. Small, pure, consequential: write it and its tests.

**Agent builds:** The public page UI, routing, not-found states, and the Playwright golden-path suite.

**Blocked by:** 03 — Handle allocation; 04 — Kit content editing; 05 — Content samples; 06 — Keycloak email flows.

**Status:** ready-for-agent

- [ ] Publishing is blocked while the owner's email is unverified; the gate is your tested rule
- [ ] `/@handle` renders the complete kit for a logged-out visitor
- [ ] Draft and unpublished kits return the Danish not-found page
- [ ] The Creator's email appears nowhere on the public page; only their public profile links do
- [ ] Playwright E2E passes the full golden path: signup → verify → build → upload → publish → view logged-out

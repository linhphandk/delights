# 04: Kit content editing

**What to build:** The Creator fills their kit on a Danish dashboard: Instagram and TikTok sections (handle + link, follower count, engagement rate), audience demographics (age ranges, gender split, top countries), and an optional per-deliverable price list in DKK. Changes autosave as draft; the public never sees them yet.

**You build:** The field rules — what makes each section valid (caps, formats, required/optional, what a "deliverable" line must look like) — written as tests first, then as small validation code.

**Agent builds:** The Diesel models and migrations, the API endpoints, the forms (react-hook-form + Radix), and autosave.

**Blocked by:** 02 — Signup → empty kit.

**Status:** ready-for-agent

- [ ] All kit sections are editable and persist across sessions
- [ ] Price list is optional; a kit without one is still valid
- [ ] Your validation rules run server-side and their tests pass
- [ ] UI shows Danish validation messages from externalized strings
- [ ] E2E: fill the kit → reload → data intact

# Waitlist Outreach POC — spec review findings (for the remote agent)

Triage: `ready-for-agent`

This file contains the review of `docs/specs/waitlist-outreach-poc.md` (also the description of Linear project **P-OUT-7 — "Nezia — Waitlist Outreach POC"**; work order: **OUT-178**, team `outcast`, label `ready-for-agent`). Four findings survived review; each is a concrete amendment. Apply them in order to: (1) this repo's spec file, (2) the P-OUT-7 project description, (3) OUT-178's agent notes. Vocabulary per `GLOSSARY.md` (Creator, not influencer). Binding ADRs: 0017 (manual sourcing + Business Discovery vetting), 0018 (scouting tracker, standalone repo), 0005 (no scraping).

## Finding 1 — The A/B split is unreadable (spec bug)

The spec splits ~200 DMs between two drafted variants but the scouting tool's table (handle, follower_count, source, state, notes) cannot record which variant a Creator received, so the most valuable POC result — which pitch won — cannot be read.

**Amendment:** add a `variant` field (`A` / `B`) to the tool's table, set when a Creator moves to `DM'd`. Add one user story:

> 10. As a Founder, I want the DM variant recorded per Creator, so that I can read which pitch converts when results come in.

## Finding 2 — Targeting has no buying signal (firmographics only)

Follower band + geography alone wastes DMs: a Creator in the 1k–50k band who never does brand work will never need a Media Kit. The strongest signal visible in manual browsing is evidence they already do collabs ("DM for collabs" in bio, brand mentions, #danskblogger / #danskinfluencer tags) — those are the people Brands actually ask for kits.

**Amendment:**
- Add to vetting: a record only advances to `vetted` with a pain signal noted (bio/post evidence of existing brand work). Source field stays.
- Add a disqualifier list to the spec (state these, don't leave implied): agencies and talent managers (they make kits for their talent), Brand accounts (not Creators), repost/meme accounts, non-Danish-content Creators, private accounts (Business Discovery cannot see them anyway).

## Finding 3 — The funnel ends at "waitlisted" (signups and replies drop into a void)

A Waitlist is an owned channel starting at signup, not a scoreboard. The spec has no post-signup touch and no DM-reply handling.

**Amendment:**
- Post-signup: every confirmed signup gets one follow-up email/message — thanks, what happens next, and the demo reel link if available. (The waitlist backend from Blocker 1 must store emails for this; a send step is part of the endpoint or a manual list.)
- DM-reply handling: replies get a same-day personal response. A Creator asking to try the tool is hand-invited into the test deployment as a design partner — 1:1, outside the funnel's measurement, never as a DM broadcast. Note such invites in the record's `notes`.

## Finding 4 — Removing the fake "800+" leaves zero proof on the page

The spec (Blocker 2) deletes the invented "Join 800+ creators" line but puts nothing in its place; the landing page then has no proof point at all.

**Amendment:** the moshi-frontpage PR must also **replace** the proof: the working demo reel ("see a real kit built in 2 minutes") and the honest live signup count once non-zero ("Join the first X creators" — real number only).

**Override, 2026-12-11 (founder's call, recorded in OUT-183):** the page carries no founder identity or name. The demo reel and the honest live signup count are the proof points; the "founder identity + name near the form" requirement is dropped.

## Checklist for the applying agent

- [ ] Finding 1: `variant` field + user story 10 → spec file + P-OUT-7 description
- [ ] Finding 2: pain-signal vetting rule + disqualifier list → spec file + P-OUT-7 description
- [ ] Finding 3: post-signup touch + reply handling → spec file + P-OUT-7 description
- [ ] Finding 4: honest-proof replacement → spec's Blocker 2 + OUT-178 agent notes
- [ ] Do not touch: DM drafts (pending native Danish review, founder's call), success criterion (≥10 / ≤3, fixed), GDPR stance, ADRs 0017/0018
- [ ] All three targets stay in sync: `docs/specs/waitlist-outreach-poc.md`, P-OUT-7 description, OUT-178 agent notes

## Context the agent cannot infer

- The waitlist backend 404 is verified: `POST https://test-api.nezia.app/api/waitlist` → 404 (2026-12-11). The route exists in no known repo — Blocker 1 stands.
- The live landing page is https://nezia.app (repo: moshi-frontpage); its `joinWaitlist` already captures PostHog only on `res.ok` — that part is correct and must be kept.
- Meta Graph API has no discovery endpoint; vetting is Business Discovery only, on the nezia professional account, dev-mode app, single user (ADR 0017).

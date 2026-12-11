# Waitlist Outreach POC (Nezia)

Triage: `ready-for-agent`

## Problem Statement

Phase 1 is built and deployed in a public test environment, but no Danish Creator has heard of Nezia. Before investing in launch or Phase 2, the founder needs one number: when a hand-picked Danish Nano/Micro Creator receives a cold Instagram DM, do they visit nezia.app and join the waitlist? This POC builds the smallest honest funnel that answers it — and the scouting tool that tracks it.

Two hard constraints shape everything here. Instagram's Graph API has **no discovery endpoint**: there is no legitimate way to list or search other users' accounts (confirmed against Meta's API surface). And public data is **not GDPR-exempt**: Danish Creators are EU data subjects, so whatever the POC stores about them must be minimal and deletable. Both constraints were already recognized in ADR 0005; this spec stays inside them.

## Solution

A measured outreach campaign, plus one small standalone tool.

**Funnel:** the nezia Instagram account warms up (bio, three posts, genuine comments on targets' posts), then DMs ~200 hand-picked Danish Creators in Danish, problem-first and honest. Every DM points at the live waitlist page **https://nezia.app**. Waitlist signups are counted; nothing points at the test-deployed app during the POC.

**Scouting tool** (separate repo, Delights stack): a single-user pipeline tracker. The founder pastes handles found by hand (hashtags, location tags); the tool vets each handle's follower count through Instagram's official **Business Discovery** API and tracks it through states: `found → vetted → followed → DM'd → replied → waitlisted`. No scraping, no discovery automation, no public exposure.

**Success criterion, fixed in advance:** ≥10 waitlist signups from ~200 DMs = the pitch works, continue to launch. ≤3 = fix the DM/offer, not the tooling.

## User Stories

1. As a Founder, I want to paste an Instagram handle I found by hand, so that it enters the pipeline without scraping anything.
2. As a Founder, I want the tool to fetch that handle's follower count via Business Discovery, so that I only spend DMs on Nano/Micro Creators (roughly 1k–50k followers).
3. As a Founder, I want handles outside the band flagged, so that I can skip them without deleting them.
4. As a Founder, I want each record tagged with its source (hashtag, location, referral), so that I learn which sourcing method works.
5. As a Founder, I want pipeline states `found → vetted → followed → DM'd → replied → waitlisted`, so that I never lose track of who is where.
6. As a Founder, I want per-state counts on one screen, so that I can read funnel progress at a glance.
7. As a Founder, I want a free-text note per Creator, so that the DM can reference something real from their profile.
8. As a Founder, I want my Meta access token loaded from the environment, never committed, so that it cannot leak.
9. As a Founder, I want to delete any record in one action, so that I can honor a deletion request immediately (GDPR).
10. As a Founder, I want the DM variant recorded per Creator, so that I can read which pitch converts when results come in.

## Implementation Decisions

- **Scope of stores:** one table — handle, follower count, source, state, variant, note, timestamps. No emails, no demographics, no exports. The tool is single-user and private; it never serves data publicly. The `variant` field (`A`/`B`) is set when a Creator moves to `DM'd`, so the most valuable POC result — which pitch converted — is readable per Creator.
- **Vetting uses Business Discovery only** (an app token for the nezia professional account looking up one known username at a time). The Meta app runs in dev mode with the founder as its only user — no app review, no permissions audit, no third-party data vendor.
- **Vetting gate — a pain signal, not just a follower count.** A record only advances to `vetted` with a pain signal noted: bio or post evidence of existing brand work ("DM for collabs" in the bio, brand mentions, #danskblogger / #danskinfluencer tags). A Creator in the band who never does brand work will never need a Media Kit; the pain signal is the buying evidence. The source field stays.
- **Disqualifiers, stated rather than implied:** agencies and talent managers (they make kits for their talent), Brand accounts (not Creators), repost/meme accounts, non-Danish-content Creators, private accounts (Business Discovery cannot see them anyway).
- **Seeds stay human.** Handles enter by paste; hashtag and location digging happen in the Instagram app, not in code. Heepsy's free tier (500 exports/month, Denmark + follower filters) is an allowed manual accelerator if hand-digging is too slow; paid discovery tiers are not.
- **Stack:** the Delights stack (Rust/Diesel/axum backend, React SPA), chosen deliberately — building the Meta OAuth + Business Discovery path here rehearses the verified-stats import scheduled for Phase 2 (ADR 0004's upgrade path).
- **Blocker 1 — waitlist backend.** The live page POSTs to `https://test-api.nezia.app/api/waitlist`, which currently returns **404**; the route exists in no repo we have. Redeploy it or replace it with a ~20-line endpoint. No DM goes out until one email survives the round trip.
- **Blocker 2 — landing-page honesty (moshi-frontpage).** Before the first DM, one PR must: remove the invented "Join 800+ creators" line, drop "no email required", drop the "Generate PDF"/"connect YouTube" overpromises (Phase 1 ships a shareable kit page with self-reported Instagram/TikTok stats — say that), and stop sending the raw email to PostHog (`posthog.capture('button_clicked', {email})` → capture without the property). Fabricated counts are misleading commercial practice in the EU and poison trust with exactly the audience being courted. The removal must not leave the page proofless: pair it with founder identity + name near the form, the working demo reel ("see a real kit built in 2 minutes"), and the honest live signup count once non-zero ("Join the first X creators" — real number only).
- **DMs:** 15–20 per day, in Danish, two drafted variants (below); the founder picks per-recipient or splits the batch 100/100. One follow-up per Creator maximum, with a new angle, never a bare nudge. No DM automation — Instagram bans it; sending is manual forever.
- **Post-signup touch:** every confirmed signup gets one follow-up email/message — thanks, what happens next, and the demo reel link if available. The Waitlist is an owned channel starting at signup, not a scoreboard; the waitlist backend from Blocker 1 must store emails for this, and a send step is part of the endpoint or a manual list.
- **DM replies:** a reply gets a same-day personal response. A Creator asking to try the tool is hand-invited into the test deployment as a design partner — 1:1, outside the funnel's measurement, never as a DM broadcast. Note such invites in the record's `notes`.
- **Account warm-up before DM #1:** bio + nezia.app link, three posts (an educational carousel on what a media kit is; a demo reel of a kit being built, outcome first; a build-in-public post), then 5–10 genuine comments per day on targets' recent posts so each DM arrives from a name they have already seen.
- **GDPR stance:** legitimate interest for a 200-person outreach list; minimal fields; delete on request; nothing published. Public ≠ exempt.

## DM drafts (Danish; native review required before sending)

**Variant A — problem-first** *(default)*
> Hej! Hurtigt spørgsmål — når en brand skriver "kan du sende din media kit?", hvad sender du så? Jeg har lavet Nezia: en gratis media kit-bygger til danske creators, færdig på 2 minutter uden Canva-kamp. Den står klar her → nezia.app. Spørg endelig hvis du vil vide mere 🙌

**Variant B — founder-transparent**
> Hej! Jeg bygger Nezia — et gratis værktøj så danske creators kan lave en professionel media kit uden Canva-bøvl. Vi er tidligt i processen, så jeg skriver personligt til creators jeg tror kan bruge den. Din kit får sin egen side: nezia.app/@ditnavn. Vær med her → nezia.app

## Testing Decisions

- Greenfield, single-user internal tool: keep checks proportional.
- **Seam 1 — pure unit tests on the band validator** (1k–50k boundaries, private/unknown accounts) and the state machine (legal transitions only, e.g. no `waitlisted` before `DM'd`).
- **Seam 2 — one E2E check:** paste a handle → the record lands in `found` → the Business Discovery adapter is exercised against a recorded fixture, not the live API. CI stays offline.

## Out of Scope

- Any scraping or pre-seeding of Media Kits (ADR 0005 — blocked on legal review; its logic applies here too).
- Follow-for-follow, mass following, unfollow churn — rejected as spam-signal tactics that degrade the account the POC depends on.
- Paid ads and paid discovery tiers (pre-revenue; validate the pitch first). SEO (the SPA's discovery weakness stands, ADR 0009).
- DM automation of any kind (Instagram ToS).
- Pointing DMs at the test-deployed app during the POC — deliberate: a reset test environment would destroy real Creators' kits mid-campaign.
- Anything in the Delights product itself. This spec changes no Phase 1 code.

## Further Notes

- Vocabulary follows `GLOSSARY.md` — **Creator**, not "influencer"; the POC targets **Nano and Micro Creators**, roughly 1k–100k followers, with the tool's vetting band set to 1k–50k.
- ADRs are binding context: this spec relies on ADR 0004 (no API stats at v1) and ADR 0005 (no scraping) and adds nothing that contradicts either. The sourcing and tooling decisions here are recorded as ADRs 0017 and 0018.
- The POC's result feeds the Phase 2 milestone decision (ADR 0003): ≥10 signups argues for launch investment; ≤3 sends the founder back to the offer, not the roadmap.
- The scouting tool lives in its own repository (the founder's decision), reusing the stack conventions from `noshi-back`/`noshi-front` (ADR 0011).

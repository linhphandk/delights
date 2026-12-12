# Waitlist Outreach POC (Nezia)

Triage: `ready-for-agent`

## Problem Statement

Phase 1 is built and deployed in a public test environment, but no Danish Creator has heard of Nezia. Before investing in launch or Phase 2, the founder needs one number: when a hand-picked Danish Nano/Micro Creator receives a cold Instagram DM, do they visit nezia.app and join the waitlist? This POC builds the smallest honest funnel that answers it — and the scouting tool that tracks it.

Two hard constraints shape everything here. Instagram's Graph API has **no discovery endpoint**: there is no legitimate way to list or search other users' accounts (confirmed against Meta's API surface). And public data is **not GDPR-exempt**: Danish Creators are EU data subjects, so whatever the POC stores about them must be minimal and deletable. Both constraints were already recognized in ADR 0005; this spec stays inside them.

## Solution

A measured outreach campaign, plus one small standalone tool.

**Funnel:** the nezia Instagram account warms up (bio, three posts, genuine comments on targets' posts), then DMs ~200 hand-picked Danish Creators in Danish, problem-first and honest. Every DM points at the live waitlist page **https://nezia.app**. Waitlist signups are counted; nothing points at the test-deployed app during the POC.

**Scouting records** (ADR 0020 as amended): one table in the product's `delights` database, applied by the backend's own Diesel migration — no app code reads or writes it, and the founder operates it with psql. Handles enter by hand (hashtag and location digging), with Heepsy's free plan (500 results/month, Denmark + follower filters) as the accelerator — the free plan has no CSV export, so follower counts are read from the search result or the profile and typed in. One row per Creator; the handle is their Instagram. States: `found → vetted → followed → DM'd → replied → waitlisted`; the schema lives in the delights-back migration, the psql cheat-sheet in `deploy/scouting/README.md`. No scraping, no discovery automation, no public exposure.

**Success criterion, fixed in advance:** ≥10 waitlist signups from ~200 DMs = the pitch works, continue to launch. ≤3 = fix the DM/offer, not the tooling.

## User Stories

1. As a Founder, I want to paste an Instagram handle I found by hand, so that it enters the pipeline without scraping anything.
2. As a Founder, I want each handle's follower count at hand — read from Heepsy's lookup or the profile — so that I only spend DMs on Nano/Micro Creators (roughly 1k–50k followers).
3. As a Founder, I want handles outside the band flagged, so that I can skip them without deleting them.
4. As a Founder, I want each record tagged with its source (hashtag, location, referral), so that I learn which sourcing method works.
5. As a Founder, I want pipeline states `found → vetted → followed → DM'd → replied → waitlisted`, so that I never lose track of who is where.
6. As a Founder, I want per-state counts on one screen, so that I can read funnel progress at a glance.
7. As a Founder, I want a free-text note per Creator, so that the DM can reference something real from their profile.
8. ~~As a Founder, I want my Meta access token loaded from the environment, never committed, so that it cannot leak.~~ *(removed by ADR 0020: the POC makes no Meta API calls; Business Discovery moves to Phase 2)*
9. As a Founder, I want to delete any record in one action, so that I can honor a deletion request immediately (GDPR).
10. ~~As a Founder, I want the DM variant recorded per Creator, so that I can read which pitch converts when results come in.~~ *(removed by founder decision 2026-12-11: pitches are not recorded per contact — the success criterion is the signup count.)*

## Implementation Decisions

- **Scope of stores:** one Postgres table (ADR 0020) — handle, follower count, source, state, pain signal, disqualified, note, timestamps. No emails, no demographics, no exports. Single-user and private; it never serves data publicly. One row per Creator: a second channel, when tracked, is a new column, never a second row. *(The DM-variant field was removed by founder decision 2026-12-11 — pitches are not recorded per contact.)*
- **Vetting is a lookup, not an import** (ADR 0020 as amended): Heepsy's free plan has no CSV export, so each candidate's follower count is read from the search result or their profile and typed in; the 1k–50k band is the `scouting_band` view. Business Discovery — the official-API check — stays deferred to Phase 2; the POC makes no Meta API calls at all.
- **Vetting gate — a pain signal, not just a follower count.** A record only advances to `vetted` with a pain signal noted: bio or post evidence of existing brand work ("DM for collabs" in the bio, brand mentions, #danskblogger / #danskinfluencer tags). A Creator in the band who never does brand work will never need a Media Kit; the pain signal is the buying evidence. The source field stays.
- **Disqualifiers, stated rather than implied:** agencies and talent managers (they make kits for their talent), Brand accounts (not Creators), repost/meme accounts, non-Danish-content Creators, private accounts (absent from Heepsy search results and invisible to the official APIs anyway).
- **Seeds stay human.** Hashtag and location digging happen in the Instagram app, not in code; Heepsy's free plan (500 results/month, Denmark + follower filters) is the accelerator on top of hand-digging; paid discovery tiers are not.
- **No stack (ADR 0020, superseding ADR 0018):** the tracker is one table in the product's `delights` database, applied by the backend's own Diesel migration — no repo, no app, no hand-applied SQL. The Meta OAuth + Business Discovery learning the old ADR banked here moves to Phase 2, where it is a requirement rather than a rehearsal.
- **Blocker 1 — waitlist backend.** The live page POSTs to `https://test-api.nezia.app/api/waitlist`, which currently returns **404**; the route exists in no repo we have. Redeploy it or replace it with a ~20-line endpoint. No DM goes out until one email survives the round trip.
- **Blocker 2 — landing-page honesty (moshi-frontpage).** Before the first DM, one PR must: remove the invented "Join 800+ creators" line, drop "no email required", drop the "Generate PDF"/"connect YouTube" overpromises (Phase 1 ships a shareable kit page with self-reported Instagram/TikTok stats — say that), and stop sending the raw email to PostHog (`posthog.capture('button_clicked', {email})` → capture without the property). Fabricated counts are misleading commercial practice in the EU and poison trust with exactly the audience being courted. The removal must not leave the page proofless: pair it with the working demo reel ("see a real kit built in 2 minutes"), and the honest live signup count once non-zero ("Join the first X creators" — real number only). **Override, 2026-12-11 (founder's call, recorded in OUT-183):** the page carries no founder identity or name; the demo reel and the live count are the proof points.
- **DMs:** 15–20 per day, in Danish, from the drafts below. One follow-up per Creator maximum, with a new angle, never a bare nudge. No DM automation — Instagram bans it; sending is manual forever. *(The 100/100 variant split was dropped with the variant tracking — 2026-12-11.)*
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

- No code ships, so no automated checks (ADR 0020). The rules the old seams guarded became schema and views: the band is the `scouting_band` view, the states are a CHECK constraint (typos impossible, ordering is the founder's discipline), per-state counts are the `scouting_pipeline` view.

## Out of Scope

- Any scraping or pre-seeding of Media Kits (ADR 0005 — blocked on legal review; its logic applies here too).
- Follow-for-follow, mass following, unfollow churn — rejected as spam-signal tactics that degrade the account the POC depends on.
- Paid ads and paid discovery tiers (pre-revenue; validate the pitch first). SEO (the SPA's discovery weakness stands, ADR 0009).
- DM automation of any kind (Instagram ToS).
- Pointing DMs at the test-deployed app during the POC — deliberate: a reset test environment would destroy real Creators' kits mid-campaign.
- Anything in the Delights product itself. This spec changes no Phase 1 code.

## Further Notes

- Vocabulary follows `GLOSSARY.md` — **Creator**, not "influencer"; the POC targets **Nano and Micro Creators**, roughly 1k–100k followers, with the tool's vetting band set to 1k–50k.
- ADRs are binding context: this spec relies on ADR 0004 (no API stats at v1) and ADR 0005 (no scraping) and adds nothing that contradicts either. The sourcing decision is ADR 0017 (amended by ADR 0020: vetting is a lookup, not an import); the tooling decision is ADR 0020 (a Postgres table in the product database, superseding ADR 0018).
- The POC's result feeds the Phase 2 milestone decision (ADR 0003): ≥10 signups argues for launch investment; ≤3 sends the founder back to the offer, not the roadmap.
- The scouting records live in the product's `delights` database, applied by the backend's Diesel migration (ADR 0020 as amended); the psql cheat-sheet is `deploy/scouting/README.md`. There is no scouting repository.

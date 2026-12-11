# Creator sourcing is manual discovery plus official-API vetting

The waitlist POC needs a list of Danish Nano and Micro Creators, and Instagram offers no legitimate way to produce one: Meta's Graph API has no discovery endpoint, and scraping violates Instagram's terms while creating a GDPR lawful-basis problem for identifiable EU residents — the same wall ADR 0005 hit for pre-seeded profiles. We decided that Creator names enter the pipeline only through human discovery (hashtag and location browsing; free-tier vendor exports used manually as accelerators), and each known handle is vetted through the official Business Discovery API on Nezia's own professional account. No scraping, no discovery automation.

## Amendment

ADR 0020 amends the vetting half of this decision for the POC: the 1k–50k band rides the Heepsy free-tier export's follower counts, and no Meta API is called before the first DM. The manual-discovery half stands unchanged, and Business Discovery itself returns in Phase 2's verified-stats work.

## Considered Options

- **Scraping Instagram** — blocked on ToS and GDPR; identical to ADR 0005's deferral.
- **Paid discovery tiers (Modash, HypeAuditor, Heepsy paid)** — deferred until the DM pitch is validated; free tiers remain allowed as manual seed sources.

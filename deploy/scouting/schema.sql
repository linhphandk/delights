-- Scouting tracker (ADR 0020): the Waitlist Outreach POC's pipeline records.
-- One table in its own database on the VM's existing Postgres instance, so a
-- full GDPR purge of the POC is one DROP DATABASE. Applied by hand; nothing
-- in the deployed product talks to this schema.

CREATE TABLE creators (
    -- Instagram username, lowercased. Lowercase-only matches the handle rules
    -- in the product spec and makes lookups predictable.
    handle       text PRIMARY KEY,

    -- From the Heepsy export; NULL for hand-dug finds until the export
    -- covers them (the vetting band needs it).
    followers    integer,

    -- hashtag | location | heepsy | referral | hand
    source       text NOT NULL,

    -- Pipeline states (spec): the CHECK catches typos; ordering is the
    -- founder's discipline — advance in sequence, never skip.
    state        text NOT NULL DEFAULT 'found'
                 CHECK (state IN
                   ('found', 'vetted', 'followed', 'dm', 'replied', 'waitlisted')),

    -- DM variant (spec Finding 1): A or B, set when the DM goes out, so the
    -- pitch comparison is readable at the end.
    variant      text CHECK (variant IN ('A', 'B')),

    -- Why this Creator needs a kit (spec Finding 2): bio/post evidence of
    -- existing brand work. A record only reaches 'vetted' with this set.
    pain_signal  text,

    -- Disqualifier reason (spec Finding 2); NULL = still in the funnel.
    disqualified text,

    note         text,
    created_at   timestamptz NOT NULL DEFAULT now(),
    updated_at   timestamptz NOT NULL DEFAULT now()
);

-- The DM-worthy list: the 1k-50k band, still qualified (user stories 2-3).
CREATE VIEW band AS
SELECT handle, followers, source, state, variant, pain_signal, note
FROM creators
WHERE followers BETWEEN 1000 AND 50000
  AND disqualified IS NULL
ORDER BY followers DESC;

-- Funnel progress at a glance (user story 6).
CREATE VIEW pipeline AS
SELECT state, count(*) AS n
FROM creators
WHERE disqualified IS NULL
GROUP BY state;

-- Which pitch converted (user story 10).
CREATE VIEW variants AS
SELECT variant,
       count(*)                                            AS dm_sent,
       count(*) FILTER (WHERE state = 'replied')           AS replies,
       count(*) FILTER (WHERE state = 'waitlisted')        AS waitlisted
FROM creators
WHERE variant IS NOT NULL
GROUP BY variant;

# Scouting tracker (ADR 0020, as amended)

One table in the product's `delights` database, applied by the backend's own
Diesel migration (`0007_scouting_creators`) — it exists after any backend
deploy; there is nothing to install or apply by hand. Operated with psql.
Heepsy's free tier supplies candidate handles and follower counts (no CSV
export on the free plan — read the counts from results or profiles and type
them in). The decision and its alternatives are in
`docs/adr/0020-scouting-tracker-is-a-postgres-table.md`.

## Connect (on the VM)

```sh
cd /srv/delights
docker compose -f docker-compose.prod.yml exec postgres psql -U delights -d delights
```

Check it's there after a deploy:

```sql
TABLE scouting_pipeline;   -- per-state counts
```

## Day-to-day (psql)

Paste a hand-dug find (handle + channel provenance; everything else optional —
`state` starts at `found`):

```sql
INSERT INTO scouting_creators (handle, source)
VALUES ('creator-navn', 'hashtag')
ON CONFLICT (handle) DO NOTHING;
```

Add the follower count when you check the profile (rows without one stay out
of `scouting_band`):

```sql
UPDATE scouting_creators SET followers = 4200, updated_at = now()
WHERE handle = 'creator-navn';
```

Advance a record (always in sequence; note the pain signal before `vetted`):

```sql
UPDATE scouting_creators SET state = 'vetted', updated_at = now()
WHERE handle = 'creator-navn';
UPDATE scouting_creators SET state = 'dm', updated_at = now()
WHERE handle = 'creator-navn';
```

Bulk-load a CSV you bring from elsewhere (e.g. an Apify free run) — three
columns, header row:

```
\copy scouting_creators (handle, followers, source) FROM 'seeds.csv' WITH (FORMAT csv, HEADER true)
```

Read the funnel:

```sql
TABLE scouting_pipeline;   -- per-state counts
TABLE scouting_band;       -- the DM-worthy list
```

Honor a deletion request:

```sql
DELETE FROM scouting_creators WHERE handle = 'creator-navn';
```

## Notes

- Disqualify rather than delete while the campaign runs (keep the counts
  honest): `UPDATE scouting_creators SET disqualified = 'agency',
  updated_at = now() WHERE handle = '...'`.
- No emails, no demographics — the minimal-fields GDPR stance is the schema.
- Backups: whatever covers `delights` covers this table (pg_dumpall).
- Retire the table when the POC ends: the migration's `down.sql` drops
  exactly what it created (`diesel migration revert`), or a plain
  `DROP TABLE scouting_creators; DROP VIEW ...` by hand.
- Schema changes go through the backend's migration path — never by hand.

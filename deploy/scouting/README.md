# Scouting tracker (ADR 0020)

One Postgres table on the VM's existing instance, operated with psql. No app,
no external tool; Heepsy's free tier supplies the handles and the follower
counts. The decision and its alternatives are in
`docs/adr/0020-scouting-tracker-is-a-postgres-table.md`.

## Apply (once, on the VM)

```sh
cd /srv/delights
docker compose -f docker-compose.prod.yml exec -T postgres \
  createdb -U delights scouting
docker compose -f docker-compose.prod.yml exec -T postgres \
  psql -U delights -d scouting < deploy/scouting/schema.sql
```

The `scouting` database sits beside `delights` and `keycloak`, so the nightly
`pg_dumpall` covers it for free. It is deliberately *not* wired into
`deploy.sh` — applying it is a hand step, like the rest of the infra.

## Day-to-day (psql)

Connect from the VM (or over SSH):

```sh
docker compose -f docker-compose.prod.yml exec postgres psql -U delights -d scouting
```

Paste a hand-dug find:

```sql
INSERT INTO creators (handle, source) VALUES ('creator-navn', 'hashtag')
ON CONFLICT (handle) DO NOTHING;
```

Import a Heepsy export (500/month on the free tier, filters: Denmark +
1k–50k followers). Trim the CSV to two columns named `handle` and `followers`,
then:

```
\copy creators (handle, followers, source) FROM 'heepsy.csv' WITH (FORMAT csv, HEADER true)
```

Advance a record (always in sequence; set the pain signal before `vetted`,
the variant at `dm`):

```sql
UPDATE creators SET state = 'vetted', updated_at = now() WHERE handle = 'creator-navn';
UPDATE creators SET state = 'dm', variant = 'A', updated_at = now() WHERE handle = 'creator-navn';
```

Read the funnel:

```sql
TABLE pipeline;   -- per-state counts
TABLE band;       -- the DM-worthy list
TABLE variants;   -- which pitch converted
```

Honor a deletion request:

```sql
DELETE FROM creators WHERE handle = 'creator-navn';
```

Retire the whole POC:

```sql
DROP DATABASE scouting;  -- run this from another database, e.g. psql -U delights -d delights
```

## Notes

- Disqualify rather than delete while the campaign runs (keep the count
  honest): `UPDATE creators SET disqualified = 'agency', updated_at = now()
  WHERE handle = '...'`.
- No emails, no demographics — the minimal-fields GDPR stance is the schema.
- Backups: whatever covers `delights` covers this database (pg_dumpall).

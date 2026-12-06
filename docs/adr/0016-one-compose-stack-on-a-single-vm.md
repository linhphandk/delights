# Phase 1 deploys as one compose stack on a single VM

The spec originally split deployment: the SPA built by GitHub Actions onto AWS S3 static hosting, and backend + Postgres + Keycloak in a compose stack on a VPS. The founder chose a simpler first deployment: **everything runs in one docker-compose stack on one VM**, including the SPA, behind Caddy with automatic TLS.

Why: one artifact to build and one place to look when something is down. Phase 1 has one small team and no scaling pressure; a CDN and split deploy add moving parts without buying anything yet. The VM is a single failure domain, accepted explicitly for the MVP.

## Considered Options

- S3 static SPA + VPS compose — deferred: the SPA is served by the same compose stack for now; the SPA is already a self-contained build, so moving it to S3 later is a deployment change, not an application change.
- Managed container platform (ECS, Fly, Render) — deferred: more infrastructure and secrets to learn than the MVP needs.
- Kubernetes — rejected for Phase 1: unjustified operational weight.

## Consequences

- Caddy is the only public entry point: ports 80/443; TLS certificates are automatic.
- Keycloak has its own hostname (`auth.<domain>`) and its own database in the same Postgres instance.
- The SPA and API share an origin, so there is no CORS configuration and no separate API hostname.
- Mailpit is a temporary production inbox until SES is wired. Its UI is exposed at `mail.<domain>` only behind Caddy HTTP basic auth, because the mailbox contains live verification and reset links; the raw port stays bound to `127.0.0.1` as a tunnel fallback. Both the hostname and the service are removed when SES takes over.
- Deploys are triggered by the `Deploy` GitHub Actions workflow after `CI` succeeds on `main`: SSH to the VM, pull the pinned commits, rebuild, then smoke-check the live URLs.
- The VM needs read access to all three private repos (a fine-grained PAT) and holds the only copy of the database and media volumes — backups are an operational requirement from day one.
- Scaling later means either a bigger VM or splitting the SPA/API out; neither requires changing domain code.

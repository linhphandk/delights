# Phase 1 serves the SPA from S3 + CloudFront and the API stack from one VM

The spec originally split deployment: the SPA built by GitHub Actions onto AWS S3 static hosting, and backend + Postgres + Keycloak in a compose stack on a VPS. Deployment was briefly simplified to everything-in-one-compose, then settled on the split again — with one change: **Caddy runs on the VM host instead of in compose**.

Final shape:

- **SPA** — built by `delights-front`'s GitHub Actions, synced to S3, served by CloudFront at `nezia.app` with HTTPS.
- **API stack** — backend, Postgres, Keycloak and a temporary Mailpit inbox as one docker-compose on a single VM, ports published only on `127.0.0.1`.
- **Caddy** — installed on the VM, terminating TLS for `api.nezia.app`, `auth.nezia.app` and `mail.nezia.app`.
- **Backend image** — `delights-back`'s GitHub Actions builds it, pushes it to GHCR, and pulls + restarts just the `backend` service on the VM.
- **Deploys** — `delights-front` and `delights-back` deploy automatically after their own `CI` succeeds on `main`; the VM's infra (compose, Caddy, Keycloak) is applied by hand with `./deploy/deploy.sh`, so this repo has no deploy workflow.

Why: static SPA hosting is cheap, fast and cacheable, and it keeps the VM for stateful services only. Keeping the API stack in one compose preserves the original operational simplicity; Caddy on the host avoids a reverse-proxy container while still automating certificates. A registry image keeps the backend's deploy in the backend's repo instead of coupling it to a root commit.

## Considered Options

- Everything in one compose on the VM — reversed: the SPA gains nothing from the VM and loses CDN caching.
- Caddy in compose — reversed: the founder wanted the proxy managed as host infrastructure, not part of the application stack.
- CloudFront routing `/api/*` to the VM (same origin) — rejected: an extra CloudFront behavior, and the API subdomain is useful on its own. The cost is a small CORS layer in the backend.
- Managed container platform (ECS, Fly, Render) — deferred: more infrastructure and secrets than the MVP needs.
- Kubernetes — rejected for Phase 1: unjustified operational weight.

## Consequences

- The SPA and API are different origins, so the backend allows CORS from `https://<domain>` via `CORS_ALLOWED_ORIGINS`; the SPA bakes `VITE_API_URL` into the build.
- Keycloak keeps its own hostname and database; the SPA's redirect URIs stay on `https://<domain>`, and Keycloak handles its own token-endpoint CORS.
- Two deploy pipelines, one per repo. A frontend-only change never rebuilds Rust, and an API change never touches CloudFront.
- The backend ships as a container image in GHCR, so the backend repo can deploy without a commit in this repo; the VM only pulls. Rollback is pinning `BACKEND_TAG` to a `sha-<short>` tag. The cost is a private package plus a registry login on the VM.
- Infrastructure changes are not automatic. That is deliberate: they are rare, they can restart Keycloak or Postgres, and a human running `./deploy/deploy.sh` sees the result. The trade-off is that a merged infra PR is not live until someone applies it.
- This repo keeps only CI (the integration suite over the pinned submodules), no deploy workflow.
- The VM is a single failure domain for accounts, kits and media; backups of both databases and the media volume are an operational requirement from day one.
- Mailpit is a temporary production inbox until SES is wired. Its UI is exposed at `mail.<domain>` only behind Caddy HTTP basic auth, because the mailbox contains live verification and reset links; the raw port stays on `127.0.0.1` as a tunnel fallback. Both the hostname and the service are removed when SES takes over.
- Scaling later means a bigger VM or moving the API behind a load balancer; the SPA stays on CloudFront either way.

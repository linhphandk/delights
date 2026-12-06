# Delights

Free Danish media kit builder for nano/micro creators. Phase 1 spec: `docs/specs/phase-1-media-kit.md`.

The backend (`backend/`) and frontend (`frontend/`) are git submodules pointing at `delights-back` and `delights-front` (ADR 0013); this repo pins the exact commits that ship together and carries the orchestration: docker-compose, Keycloak realm config, CI.

## Run the stack

```sh
git clone --recurse-submodules git@github.com:linhphandk/delights.git
cd delights
docker compose --profile full up -d --build --wait
```

- SPA: http://localhost:3000 (shows the live API health)
- API: http://localhost:8080 (health + `/api-docs`)
- Keycloak console: http://localhost:8090 (admin / admin)
- Dev inbox: http://localhost:8025 — Mailpit catches every email Keycloak sends (verification, password reset). The realm's SMTP points at Mailpit in dev; production swaps in SES's SMTP endpoint.

## Local dev

`docker compose up -d` starts only the dev deps (postgres + keycloak); run the backend and frontend natively:

```sh
docker compose up -d
DATABASE_URL=postgres://delights:delights@localhost:5432/delights cargo run   # backend/
npm run dev                                                                   # frontend/
```

## CI

Each repo gates its own checks (backend: rustfmt/clippy/cargo test; frontend: typecheck/vitest/build); this repo's CI boots the compose stack and runs the Playwright smoke test.

## Deploy

Production splits by repo: `delights-front` deploys the SPA to S3 + CloudFront, `delights-back` builds and pushes its image to GHCR and restarts it on the VM, and this repo holds the VM's compose stack (Postgres, Keycloak, Mailpit) and host Caddy, applied by hand with `./deploy/deploy.sh`. Start with `docs/deploy-checklist.md`, then `docs/deploy.md` for the detail: AWS, the VM, secrets, rollback and backups.

The sub-repos are private, so this repo's CI clones them with a PAT stored as the `SUBMODULE_TOKEN` secret (fine-grained, Contents: read on delights-back and delights-front).

# Deploying Delights

Phase 1 runs as **one docker-compose stack on a single VM** (ADR 0016): Caddy
terminates TLS, the SPA and API are served from the same origin, and Postgres,
Keycloak and Mailpit sit on the internal network.

```
internet ──443──> caddy ──> frontend (nginx) ──/api──> backend ──> postgres
                     └────> keycloak ──> postgres (keycloak db)
                                   └────> mailpit (SMTP, localhost inbox)
```

- App: `https://nezia.app`
- Keycloak: `https://auth.nezia.app`
- Mailpit: `127.0.0.1:8025` on the VM only — reach it through an SSH tunnel

## One-time VM setup

1. **DNS** — point both names at the VM's public IPv4:

   | Name | Type | Value |
   | --- | --- | --- |
   | `nezia.app` | A | VM IP |
   | `auth.nezia.app` | A | VM IP |

2. **Firewall** — allow SSH, HTTP and HTTPS only:

   ```sh
   sudo ufw allow 22/tcp
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw enable
   ```

3. **Docker** — install Docker Engine + the compose plugin (Docker's official
   install script or distro packages), then let the deploy user run it:

   ```sh
   sudo usermod -aG docker "$USER"
   ```

4. **Repo access** — the three repos are private. Create a fine-grained PAT
   with read-only Contents access to `delights`, `delights-back` and
   `delights-front`, then clone over HTTPS with it:

   ```sh
   git config --global url."https://<token>@github.com/".insteadOf "git@github.com:"
   sudo mkdir -p /srv/delights && sudo chown "$USER" /srv/delights
   git clone --recurse-submodules https://github.com/linhphandk/delights.git /srv/delights
   ```

5. **Environment** — create the secrets file (never committed):

   ```sh
   cd /srv/delights
   cp deploy/.env.example .env
   # edit .env: ACME email, two long random passwords
   chmod 600 .env
   ```

6. **First deploy**:

   ```sh
   ./deploy/deploy.sh
   ```

   Caddy obtains certificates on first request; give DNS a few minutes.

## Automatic deploys

`.github/workflows/deploy.yml` runs after the `CI` workflow succeeds on `main`:
it SSHes to the VM, runs `deploy/deploy.sh` (pull pins → rebuild → wait for
health), then smoke-checks the app, the SPA and the Keycloak discovery
document. A failed smoke check fails the workflow.

Configure these in the repository:

| Kind | Name | Value |
| --- | --- | --- |
| secret | `DEPLOY_HOST` | VM hostname or IP |
| secret | `DEPLOY_USER` | SSH user with docker access |
| secret | `DEPLOY_SSH_KEY` | private key whose public half is in the VM's `authorized_keys` |
| variable | `PROD_DOMAIN` | `nezia.app` (optional; this is the fallback) |
| variable | `PROD_AUTH_DOMAIN` | `auth.nezia.app` (optional; this is the fallback) |
| variable | `DEPLOY_PATH` | `/srv/delights` (optional; this is the fallback) |

The VM needs the PAT from step 4 so `deploy.sh` can pull the root repo and its
submodules. Rotate it when it expires.

## Operations

```sh
cd /srv/delights
docker compose -f docker-compose.prod.yml ps
docker compose -f docker-compose.prod.yml logs -f backend
docker compose -f docker-compose.prod.yml restart backend
```

**Mailpit** — until SES is wired, every verification and reset email lands in
the VM-local inbox. On your laptop:

```sh
ssh -L 8025:127.0.0.1:8025 <user>@<vm>
# open http://localhost:8025
```

Real creators cannot verify their email until SES replaces Mailpit, so treat
this deployment as private until then.

**Backups** — the data lives in two named volumes. Dump **all** databases
(`delights` and Keycloak's `keycloak`), not just the app's:

```sh
docker compose -f docker-compose.prod.yml exec -T postgres \
  pg_dumpall -U delights > "delights-$(date +%F).sql"
docker run --rm -v delights_media_data:/media -v "$PWD":/backup alpine \
  tar czf /backup/media-$(date +%F).tar.gz -C /media .
```

**Updating** — merge to `main`; the Actions workflow deploys on green CI. To
deploy by hand, run `./deploy/deploy.sh`.

**Realm changes** — Keycloak imports `deploy/realm/delights-realm.json` only
when the `delights` realm does not exist yet (first boot on an empty database).
Later realm edits go through the admin console at
`https://auth.nezia.app/admin`, or require recreating the realm.

## Switching to SES later

1. Request SES production access and verify the sending domain.
2. Update the realm's SMTP settings (Keycloak admin console at
   `https://auth.nezia.app/admin`, Realm settings → Email) to the SES SMTP
   endpoint, port 587, STARTTLS, with SES SMTP credentials.
3. Remove the `mailpit` service from `docker-compose.prod.yml` and the
   `127.0.0.1:8025` binding, then redeploy.
4. Send a test email from the console and confirm a real inbox receives it.

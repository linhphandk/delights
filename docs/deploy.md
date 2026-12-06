# Deploying Delights

> First time? Follow `docs/deploy-checklist.md` — same steps, ticked off in
> order, with the command that proves each one.

Two pipelines deploy automatically, one per app repo; the VM's infrastructure is
applied by hand:

```
browser
  ├─ https://nezia.app        CloudFront ── S3 (SPA build)              [delights-front]
  ├─ https://api.nezia.app    Caddy ── backend image ── postgres        [delights-back]
  ├─ https://auth.nezia.app   Caddy ── keycloak ── postgres (kc db)     [delights]
  └─ https://mail.nezia.app   Caddy (basic auth) ── mailpit             [delights]
```

| Repo | Owns | Deploy |
| --- | --- | --- |
| `delights-back` | Rust API | on green `main`: build image, push to GHCR, pull + restart `backend` on the VM |
| `delights-front` | SPA | on green `main`: build, sync to S3, invalidate CloudFront |
| `delights` | VM infra: compose, Postgres, Keycloak, Mailpit, host Caddy | by hand: `./deploy/deploy.sh` on the VM |

A backend change deploys the backend by itself. This repo has no deploy
workflow: its changes are rare, and they are applied when you SSH in and run
the script. This repo's only workflow is CI, which boots the whole stack and
runs the Playwright suite against the pinned submodules.

## 1. SPA: S3 + CloudFront

Create these in AWS (region is yours; `eu-central-1` is the default in CI):

1. **S3 bucket** — private, Block Public Access on. The bucket only exists as
   a CloudFront origin; never enable static website hosting.
2. **CloudFront distribution**:
   - Origin: the bucket, using **Origin Access Control (OAC)**. Apply the
     generated bucket policy so only the distribution can read it.
   - Alternate domain name: `nezia.app`, with an ACM certificate requested in
     **`us-east-1`** (CloudFront requirement) covering `nezia.app`.
   - Default root object: `index.html`.
   - Custom error responses: **403** and **404** → `/index.html`, HTTP 200.
     This is what makes `/media-kit/<handle>` deep links work.
   - Cache policy: `CachingOptimized` is fine; the deploy sets `Cache-Control`
     on the objects themselves.
3. **DNS** — `nezia.app` as an ALIAS/CNAME to the distribution domain.
4. **GitHub (delights-front)** — secrets/variables from the table below.

The workflow builds with `VITE_API_URL=https://api.nezia.app` and
`VITE_KEYCLOAK_URL=https://auth.nezia.app`, refuses to deploy if the API URL
is missing from the bundle, syncs `dist/`, invalidates CloudFront, then checks
`/` and a deep link.

## 2. VM: API stack + host Caddy

### One-time setup

1. **DNS** — point the three API hostnames at the VM's public IPv4:

   | Name | Type | Value |
   | --- | --- | --- |
   | `api.nezia.app` | A | VM IP |
   | `auth.nezia.app` | A | VM IP |
   | `mail.nezia.app` | A | VM IP |

2. **Firewall** — allow SSH, HTTP and HTTPS only. On EC2 that is the security
   group; on Debian/Ubuntu with UFW:

   ```sh
   sudo ufw allow 22/tcp
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw enable
   ```

3. **Docker** — install Docker Engine + the compose plugin, then:

   ```sh
   sudo usermod -aG docker "$USER"
   ```

4. **Repo access** — the repos are private. Create a fine-grained PAT with
   read-only Contents access to `delights`, `delights-back` and
   `delights-front`, plus **read:packages** so the VM can pull the backend
   image. Then clone this repo over HTTPS (no submodules — the VM never builds
   from source):

   ```sh
   git config --global url."https://<token>@github.com/".insteadOf "git@github.com:"
   sudo mkdir -p /srv/delights && sudo chown "$USER" /srv/delights
   git clone https://github.com/linhphandk/delights.git /srv/delights
   ```

5. **Image registry access** — the backend image is a GHCR package. Pick one:

   - **Public package** (simplest): GitHub → your profile → Packages →
     `delights-back` → Package settings → Change visibility → Public. No login
     on the VM.
   - **Private package**: create a classic PAT with `read:packages` and log in:

     ```sh
     echo "<token>" | docker login ghcr.io -u <your-github-user> --password-stdin
     ```

   Then prove the VM can reach it — `GITHUB_TOKEN` from Actions does not exist
   here, so this is the only check that matters:

   ```sh
   docker manifest inspect ghcr.io/linhphandk/delights-back:latest >/dev/null && echo reachable
   ```

6. **Compose environment** — create `/srv/delights/.env`:

   ```sh
   cd /srv/delights
   cp deploy/.env.example .env
   # DOMAIN, AUTH_DOMAIN, two random passwords, optional BACKEND_TAG
   chmod 600 .env
   ```

7. **Caddy** — install it.

   On Debian/Ubuntu, from the apt repo:

   ```sh
   sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
   curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' \
     | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
   curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' \
     | sudo tee /etc/apt/sources.list.d/caddy-stable.list
   sudo apt update && sudo apt install -y caddy
   ```

   On Amazon Linux 2023 there is no apt. Use the static release binary:

   ```sh
   VER=$(curl -fsSL https://api.github.com/repos/caddyserver/caddy/releases/latest \
     | sed -n 's/.*"tag_name": "v\([0-9.]*\)".*/\1/p')
   curl -fsSLO "https://github.com/caddyserver/caddy/releases/download/v${VER}/caddy_${VER}_linux_amd64.tar.gz"
   tar xzf "caddy_${VER}_linux_amd64.tar.gz" caddy
   sudo install -m 0755 caddy /usr/bin/caddy
   sudo useradd --system --home /var/lib/caddy --create-home --shell /usr/sbin/nologin caddy
   sudo install -d -m 0755 -o caddy -g caddy /var/lib/caddy /var/log/caddy
   sudo tee /etc/systemd/system/caddy.service >/dev/null <<'EOF'
   [Unit]
   Description=Caddy
   Documentation=https://caddyserver.com/docs/
   After=network.target network-online.target
   Requires=network-online.target

   [Service]
   Type=notify
   User=caddy
   Group=caddy
   ExecStart=/usr/bin/caddy run --environ --config /etc/caddy/Caddyfile
   ExecReload=/usr/bin/caddy reload --config /etc/caddy/Caddyfile --force
   TimeoutStopSec=5s
   LimitNOFILE=1048576
   PrivateTmp=true
   ProtectSystem=full
   AmbientCapabilities=CAP_NET_BIND_SERVICE
   EnvironmentFile=-/etc/caddy/delights.env

   [Install]
   WantedBy=multi-user.target
   EOF
   sudo systemctl daemon-reload
   ```

   Point Caddy at the repo's config and give it its environment:

   ```sh
   sudo ln -sf /srv/delights/deploy/Caddyfile /etc/caddy/Caddyfile
   sudo cp deploy/caddy.env.example /etc/caddy/delights.env
   sudo chmod 600 /etc/caddy/delights.env
   # edit /etc/caddy/delights.env: domains, ACME email, Mailpit basic-auth hash
   ```

   Generate the Mailpit hash with the installed binary:

   ```sh
   caddy hash-password --plaintext 'your-password'
   ```

   The Amazon Linux unit above already reads the env file. A packaged Debian
   unit does not, so add a drop-in:

   ```sh
   sudo mkdir -p /etc/systemd/system/caddy.service.d
   sudo tee /etc/systemd/system/caddy.service.d/delights.conf >/dev/null <<'EOF'
   [Service]
   EnvironmentFile=/etc/caddy/delights.env
   EOF
   sudo systemctl daemon-reload
   ```

   Then start it once DNS resolves (certificates are issued on demand):

   ```sh
   sudo systemctl enable --now caddy
   ```

8. **Deploy permissions** — `deploy.sh` reloads Caddy:

   ```sh
   echo "$USER ALL=(root) NOPASSWD: $(command -v systemctl) reload caddy" \
     | sudo tee /etc/sudoers.d/delights-caddy >/dev/null
   sudo chmod 440 /etc/sudoers.d/delights-caddy
   sudo visudo -c
   ```

9. **First deploy**:

   ```sh
   ./deploy/deploy.sh
   ```

   Caddy obtains certificates on first request; give DNS a few minutes.

## 3. GitHub configuration

The backend's deploy authenticates with a plain `ssh` step: the workflow writes
`DEPLOY_SSH_KEY` to a file, pins the host key from `DEPLOY_KNOWN_HOSTS`, then
runs from the clone at `DEPLOY_PATH`. Generate the host-key line once:

```sh
ssh-keyscan -H <vm-ip> 2>/dev/null
```

Paste the whole output into the `DEPLOY_KNOWN_HOSTS` secret. Regenerate it if
the VM is rebuilt (or after rotating its host keys), or every deploy fails with
`Host key verification failed`.

**`delights-back` (image + deploy)** — after `CI` succeeds on `main`:

| Kind | Name | Value |
| --- | --- | --- |
| secret | `DEPLOY_HOST` | VM hostname or IP |
| secret | `DEPLOY_USER` | SSH user with docker access |
| secret | `DEPLOY_SSH_KEY` | private key whose public half is on the VM |
| secret | `DEPLOY_KNOWN_HOSTS` | `ssh-keyscan -H <vm>` output |
| variable | `PROD_API_URL` | `https://api.nezia.app` (fallback) |
| variable | `DEPLOY_PATH` | `/srv/delights` (fallback) |

It builds `ghcr.io/linhphandk/delights-back`, tags it `latest` and `sha-<short>`,
then pulls and restarts only the `backend` service on the VM. Until the four
secrets exist, the workflow still builds and publishes the image and fails at
the deploy step with the list of missing secrets.

**`delights-front` (SPA)** — after `CI` succeeds on `main`:

| Kind | Name | Value |
| --- | --- | --- |
| secret | `AWS_ACCESS_KEY_ID` | IAM user able to write the bucket + invalidate the distribution |
| secret | `AWS_SECRET_ACCESS_KEY` | its secret |
| variable | `S3_BUCKET` | bucket name |
| variable | `CLOUDFRONT_DISTRIBUTION_ID` | distribution id |
| variable | `PROD_API_URL` | `https://api.nezia.app` (fallback) |
| variable | `PROD_AUTH_URL` | `https://auth.nezia.app` (fallback) |
| variable | `PROD_SITE_URL` | `https://nezia.app` (fallback) |
| variable | `AWS_REGION` | `eu-central-1` (fallback) |

## CORS

The backend allows browser calls from `https://${DOMAIN}` (set in the VM
`.env`, wired into `CORS_ALLOWED_ORIGINS`). If you add `www.` or another
origin, widen that variable; no other CORS configuration exists.

## Operations

```sh
cd /srv/delights
docker compose -f docker-compose.prod.yml ps
docker compose -f docker-compose.prod.yml logs -f backend
docker compose -f docker-compose.prod.yml restart backend
sudo journalctl -u caddy -f
```

**Infra changes** — compose, Caddyfile, realm or init SQL changes land in
`main`, then:

```sh
ssh <user>@<vm>
cd /srv/delights && ./deploy/deploy.sh
```

The script pulls `main`, pulls images, restarts what changed and reloads Caddy.
It never builds anything.

**Backend versions** — every deploy keeps the previous images on disk. Roll
back by pinning the tag that was published for that commit:

```sh
# .env
BACKEND_TAG=sha-abc1234
```

```sh
docker compose -f docker-compose.prod.yml pull backend
docker compose -f docker-compose.prod.yml up -d --wait backend
```

While `BACKEND_TAG` is pinned, backend deploys pull that tag and change nothing;
set it back to `latest` (or delete the line) to resume.

**Mailpit** — until SES is wired, verification and reset mail lands here. It is
exposed at `https://mail.nezia.app` behind HTTP basic auth:

- user: `MAILPIT_UI_USER` from `/etc/caddy/delights.env`
- password: the plaintext behind `MAILPIT_UI_PASSWORD_HASH`

The mailbox holds live verification and password-reset links, so treat those
credentials like production admin credentials and rotate them if they leak.
The SSH tunnel still works as a fallback:

```sh
ssh -L 8025:127.0.0.1:8025 <user>@<vm>
# open http://localhost:8025
```

Real creators cannot verify their email until SES replaces Mailpit, so treat
this deployment as private until then.

**Backups** — the data lives in two named volumes. Dump **all** databases
(`delights` and Keycloak's `keycloak`):

```sh
docker compose -f docker-compose.prod.yml exec -T postgres \
  pg_dumpall -U delights > "delights-$(date +%F).sql"
docker run --rm -v delights_media_data:/media -v "$PWD":/backup alpine \
  tar czf /backup/media-$(date +%F).tar.gz -C /media .
```

**Realm changes** — Keycloak imports `deploy/realm/delights-realm.json` only
when the realm does not exist yet. Later edits go through
`https://auth.nezia.app/admin`, or require recreating the realm.

**Caddy config changes** — commit `deploy/Caddyfile`; the next
`./deploy/deploy.sh` reloads it. The env file stays on the VM.

## Switching to SES later

1. Request SES production access and verify the sending domain.
2. Update the realm's SMTP settings (Keycloak admin console, Realm settings →
   Email) to the SES SMTP endpoint, port 587, STARTTLS, with SES SMTP
   credentials.
3. Remove the `mailpit` service from `docker-compose.prod.yml`, the
   `mail.{$DOMAIN}` site from `deploy/Caddyfile`, and the two `MAILPIT_UI_*`
   variables from `/etc/caddy/delights.env`, then redeploy.
4. Send a test email from the console and confirm a real inbox receives it.

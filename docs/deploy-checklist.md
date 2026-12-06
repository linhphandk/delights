# Deploy checklist

One page to tick off before Delights is live. Every step links back to the
detail in `docs/deploy.md`; this file is only the order and the proof.

Legend: **VM** = the API host, **AWS** = the S3/CloudFront account.

## 0. Inputs you need

- [ ] A VM with a public IPv4 (2 vCPU / 4 GB is enough), SSH access as a sudoer
- [ ] DNS control over `nezia.app`
- [ ] An AWS account (S3, CloudFront, ACM)
- [ ] A GitHub fine-grained PAT: Contents read on all three repos, Packages read
- [ ] An SSH key pair for deploys (public half on the VM)

## 1. DNS

- [ ] `A api.nezia.app` → VM IP
- [ ] `A auth.nezia.app` → VM IP
- [ ] `A mail.nezia.app` → VM IP
- [ ] `nezia.app` → CloudFront distribution (after step 2)

```sh
for h in api auth mail; do dig +short $h.nezia.app; done   # must print the VM IP
```

## 2. SPA: S3 + CloudFront (AWS)

- [ ] Bucket created, Block Public Access **on**, static website hosting **off**
- [ ] CloudFront origin = bucket with OAC, generated bucket policy applied
- [ ] ACM certificate for `nezia.app` in **us-east-1**
- [ ] Alternate domain `nezia.app` attached
- [ ] Default root object `index.html`
- [ ] Custom error responses 403 **and** 404 → `/index.html`, status 200
- [ ] `A nezia.app` → distribution

## 3. VM base

- [ ] Firewall: the EC2 security group (or UFW on Debian/Ubuntu) allows 22/80/443, nothing else
- [ ] Docker Engine + compose plugin installed, user in the `docker` group
- [ ] Repo cloned at `/srv/delights` (no submodules needed)
- [ ] GHCR access works — **one** of:
  - [ ] the `delights-back` package is **Public**: GitHub → your profile → Packages → `delights-back` → Package settings → Change visibility
  - [ ] or it stays private and a classic PAT with `read:packages` is logged in:
        `echo "$PAT" | docker login ghcr.io -u <user> --password-stdin`
- [ ] `docker manifest inspect ghcr.io/linhphandk/delights-back:latest` prints a manifest
- [ ] `cp deploy/.env.example .env`, filled, `chmod 600 .env`

There is no Actions token on the VM — `GITHUB_TOKEN` only exists inside a
workflow — so `compose pull` fails with `denied` until one of the GHCR rows
above is true.

```sh
docker compose version
docker manifest inspect ghcr.io/linhphandk/delights-back:latest >/dev/null && echo "image reachable"
```

## 4. Caddy on the host

- [ ] Caddy installed (apt repo on Debian/Ubuntu, static binary + systemd unit on Amazon Linux 2023 — `docs/deploy.md` §2.7)
- [ ] `/etc/caddy/Caddyfile` symlinked to `/srv/delights/deploy/Caddyfile`
- [ ] `/etc/caddy/delights.env` written (domains, ACME email, Mailpit hash), `chmod 600`
- [ ] the unit loads that env file (`EnvironmentFile=` — in the unit or a drop-in)
- [ ] `sudoers.d/delights-caddy` allows `systemctl reload caddy`
- [ ] `sudo systemctl enable --now caddy`

```sh
sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
sudo systemctl status caddy
```

## 5. First apply

- [ ] `./deploy/deploy.sh` succeeds

```sh
curl -fsS http://127.0.0.1:8080/health                 # backend up
curl -fsS http://127.0.0.1:8090/realms/delights         # keycloak up
curl -fsS https://api.nezia.app/health                 # TLS + proxy
curl -fsS https://auth.nezia.app/realms/delights/.well-known/openid-configuration
curl -s -o /dev/null -w '%{http_code}\n' https://mail.nezia.app   # 401 without creds
```

## 6. GitHub configuration

**`delights-back`** — Settings → Secrets and variables → Actions

- [ ] `DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_SSH_KEY`, `DEPLOY_KNOWN_HOSTS`
- [ ] Variables `PROD_API_URL`, `DEPLOY_PATH`
- [ ] Actions → **Deploy API** → Run workflow → green, and `backend` restarted on the VM

**`delights-front`** — same screen

- [ ] `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`
- [ ] Variables `S3_BUCKET`, `CLOUDFRONT_DISTRIBUTION_ID`, `PROD_API_URL`,
      `PROD_AUTH_URL`, `PROD_SITE_URL`, `AWS_REGION`
- [ ] Actions → **Deploy SPA** → Run workflow → green

```sh
curl -fsS https://nezia.app/ | head -1
curl -fsS https://nezia.app/media-kit/does-not-exist >/dev/null   # SPA fallback, 200
```

## 7. End to end

- [ ] Sign up at `https://nezia.app`, land on a dashboard
- [ ] Verification mail appears at `https://mail.nezia.app`
- [ ] Verify, then create the kit, upload a sample, publish
- [ ] Open `/media-kit/<handle>` in a private window
- [ ] Rollback rehearsal: set `BACKEND_TAG=sha-<older>` in `.env`, `compose pull backend && up -d backend`, confirm the old behaviour, then unpin

## 8. Day two

- [ ] Nightly backup installed (`pg_dumpall` + media volume, see `docs/deploy.md`)
- [ ] Mailpit credentials noted somewhere safe (they mint password resets)
- [ ] SES production access requested; swap when granted

## Red flags

- `Host key verification failed` → regenerate `DEPLOY_KNOWN_HOSTS`
- `missing secrets: DEPLOY_…` → the backend's SSH secrets are unset (step 6); the image is still published, so only that step needs a re-run
- `pull access denied` for the backend image → the VM's GHCR login or PAT scope
- `502` from `api.nezia.app` → backend container down: `compose logs backend`
- Deploy API red but the image step green → only the SSH step failed; check the four secrets

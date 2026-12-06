#!/usr/bin/env bash
# Deploy the VM's infrastructure from this repo: pull the pinned commits and
# images, start the stack, reload host Caddy, prune. The backend image is built
# and deployed by delights-back, the SPA by delights-front; this script only
# pulls whatever tag `.env` names (default `latest`).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  echo "missing $ROOT/.env — copy deploy/.env.example and fill it" >&2
  exit 1
fi

echo "==> pulling main and submodule pins"
git fetch --prune origin
git checkout main
git pull --ff-only origin main
git submodule update --init --recursive

echo "==> pulling images and starting the stack"
docker compose -f docker-compose.prod.yml pull
docker compose -f docker-compose.prod.yml up -d --wait

echo "==> reloading Caddy"
sudo -n systemctl reload caddy

echo "==> pruning dangling images"
docker image prune -f >/dev/null

echo "deployed $(git rev-parse --short HEAD)"

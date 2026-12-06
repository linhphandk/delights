#!/usr/bin/env bash
# Apply infrastructure changes to the VM by hand: pull this repo, pull images,
# start the stack, reload host Caddy, prune. The backend image is built and
# deployed by delights-back, the SPA by delights-front; this script only pulls
# whatever `BACKEND_TAG` names (default `latest`).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  echo "missing $ROOT/.env — copy deploy/.env.example and fill it" >&2
  exit 1
fi

echo "==> pulling main"
git fetch --prune origin
git checkout main
git pull --ff-only origin main

echo "==> pulling images and starting the stack"
docker compose -f docker-compose.prod.yml pull
docker compose -f docker-compose.prod.yml up -d --wait

echo "==> reloading Caddy"
sudo -n systemctl reload caddy

echo "==> pruning dangling images"
docker image prune -f >/dev/null

echo "deployed $(git rev-parse --short HEAD)"

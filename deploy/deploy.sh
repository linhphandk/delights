#!/usr/bin/env bash
# Deploy the production stack on the VM. Idempotent: pull the pinned commits,
# rebuild changed images, wait for health, then prune dangling images.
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

echo "==> building and starting the stack"
docker compose -f docker-compose.prod.yml up -d --build --wait

echo "==> pruning dangling images"
docker image prune -f >/dev/null

echo "deployed $(git rev-parse --short HEAD)"

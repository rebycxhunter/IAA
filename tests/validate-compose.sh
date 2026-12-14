#!/usr/bin/env bash
# Validates both Compose projects. Run on either VM (requires Docker).
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose -f lab/docker-compose.yml config > /dev/null
docker compose -f elk/docker-compose.yml config > /dev/null
echo "Compose files valid."

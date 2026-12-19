#!/usr/bin/env bash
# Create Kibana Security detection rules from this directory via the API.
# Usage: KIBANA_PASSWORD=<password> ./apply-rules.sh [kibana_base_url]
# Default URL: http://localhost:5601. Existing rule_ids are not overwritten.
set -euo pipefail

BASE="${1:-http://localhost:5601}"
DIR="$(cd "$(dirname "$0")" && pwd)"
USERNAME="${KIBANA_USERNAME:-elastic}"
PASSWORD="${KIBANA_PASSWORD:?Set KIBANA_PASSWORD to the Kibana login password}"

for f in "$DIR"/*.json; do
  echo "Creating $(basename "$f") ..."
  curl --fail-with-body -sS -u "$USERNAME:$PASSWORD" \
    -X POST "$BASE/api/detection_engine/rules" \
    -H 'kbn-xsrf: true' -H 'Content-Type: application/json' \
    --data-binary "@$f"
  echo
  echo
done

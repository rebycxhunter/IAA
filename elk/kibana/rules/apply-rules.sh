#!/usr/bin/env bash
# Apply all Kibana alerting rules in this directory via the Kibana API.
# Usage: ./apply-rules.sh [kibana_base_url]   (default http://localhost:5601)
# Requires the Kibana port forward: ssh -L 5601:192.168.1.223:5601 root@<elk01>
set -euo pipefail

BASE="${1:-http://localhost:5601}"
DIR="$(cd "$(dirname "$0")" && pwd)"

for f in "$DIR"/*.json; do
  echo "Applying $(basename "$f") ..."
  curl -s -X POST "$BASE/api/alerting/rule" \
    -H 'kbn-xsrf: true' -H 'Content-Type: application/json' \
    --data-binary "@$f" | head -c 400
  echo
  echo
done

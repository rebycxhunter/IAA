#!/usr/bin/env bash
# GhostWire scenario manager (runs inside GW-LIN-ATTACK01 on IAA-LAB01).
# Usage:
#   ghostwire.sh list                     list available scenarios
#   ghostwire.sh run <scenario> [target]  run a scenario against a target endpoint
# Targets default to IAA-LIN-RESEARCH-01 (192.168.50.11).
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SCENARIOS_DIR="$DIR/scenarios"
DEFAULT_TARGET_IP="192.168.50.11"
DEFAULT_TARGET_HOST="IAA-LIN-RESEARCH-01"

case "${1:-}" in
  list)
    echo "Available GhostWire scenarios:"
    for f in "$SCENARIOS_DIR"/*.sh; do
      echo "  $(basename "$f" .sh)"
    done
    ;;
  run)
    scenario="${2:?usage: ghostwire.sh run <scenario> [target_ip]}"
    target_ip="${3:-$DEFAULT_TARGET_IP}"
    target_host="$DEFAULT_TARGET_HOST"
    [ "$target_ip" != "$DEFAULT_TARGET_IP" ] && target_host="$target_ip"
    script="$SCENARIOS_DIR/$scenario.sh"
    [ -f "$script" ] || { echo "unknown scenario: $scenario (see: ghostwire.sh list)" >&2; exit 1; }
    echo "[*] GhostWire: running scenario '$scenario' against $target_host ($target_ip)"
    bash "$script" "$target_ip" "$target_host"
    echo "[*] GhostWire: scenario '$scenario' finished"
    ;;
  *)
    echo "usage: ghostwire.sh list | run <scenario> [target_ip]" >&2
    exit 1
    ;;
esac

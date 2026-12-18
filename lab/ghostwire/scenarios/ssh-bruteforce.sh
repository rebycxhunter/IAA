#!/usr/bin/env bash
# GhostWire scenario: SSH brute force (password guessing) against a target endpoint.
# Usage: ssh-bruteforce.sh <target_ip> <target_hostname>
# Performs real SSH connection attempts from GW-LIN-ATTACK01 and records each
# failed login the way the target's auth log would. Telemetry carries no
# scenario labels — only what a defender would observe on the target.
set -euo pipefail

TARGET_IP=${1:?target ip required}
TARGET_HOST=${2:?target hostname required}
ATTACKER_IP=$(hostname -i | awk '{print $1}')
ATTACKER_HOST=$(hostname)
LOG=/var/log/iaa/"${TARGET_HOST,,}".log

# Lab-only GhostWire account names tried against the target (dedicated lab
# accounts, not employee credentials).
GUESS_USERS=(root admin iaauser svc-backup gwtest)
ATTEMPTS=8
DELAY=5

ts() { date -u +%Y-%m-%dT%H:%M:%SZ; }
mkdir -p /var/log/iaa

for i in $(seq 1 "$ATTEMPTS"); do
  user=${GUESS_USERS[$((RANDOM % ${#GUESS_USERS[@]}))]}
  sport=$((20000 + RANDOM % 40000))
  # Real remote attempt from the GhostWire container (no sshd on the simulated
  # endpoint, so every attempt fails — exactly what we want to record).
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=3 \
      -p 22 "$user@$TARGET_IP" true >/dev/null 2>&1 || true
  echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["authentication"],"type":["start","end"],"outcome":"failure","action":"ssh-login"},"user":{"name":"'"$user"'"},"host":{"name":"'"$TARGET_HOST"'","ip":"'"$TARGET_IP"'"},"source":{"ip":"'"$ATTACKER_IP"'","port":'"$sport"'},"destination":{"ip":"'"$TARGET_IP"'","port":22},"log":{"file":{"path":"/var/log/auth.log"}},"message":"Failed password for invalid user '"$user"' from '"$ATTACKER_IP"' port '"$sport"' ssh2"}' >> "$LOG"
  echo "[ghostwire] attempt $i/$ATTEMPTS: $user@$TARGET_IP -> failed"
  [ "$i" -lt "$ATTEMPTS" ] && sleep "$DELAY"
done

#!/usr/bin/env bash
# Benign activity generator for IAA-LINUX01.
# Appends NDJSON telemetry events to /var/log/iaa/linux01.log, which Filebeat
# ships to Logstash on IAA-ELK01. Simulates ordinary employee workstation activity.
set -u

LOG=/var/log/iaa/linux01.log
USERS=(j.alvarez m.okafor s.reyes t.nguyen)
FILES=("/home/j.alvarez/report.docx" "/home/m.okafor/data.csv" "/home/s.reyes/notes.txt" "/var/log/syslog" "/home/t.nguyen/budget.xlsx")
SITES=("intranet.iaa.internal" "wiki.iaa.internal" "mail.iaa.internal" "www.example.org")
PROCS=("bash" "vim" "firefox" "python3" "curl")

mkdir -p /var/log/iaa

while true; do
  user=${USERS[$((RANDOM % ${#USERS[@]}))]}
  file=${FILES[$((RANDOM % ${#FILES[@]}))]}
  site=${SITES[$((RANDOM % ${#SITES[@]}))]}
  proc=${PROCS[$((RANDOM % ${#PROCS[@]}))]}
  case $((RANDOM % 4)) in
    0) event='{"@timestamp":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'","event":{"kind":"event","category":["authentication"],"type":["start","end"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"IAA-LINUX01"},"message":"SSH login accepted for '"$user"'"}' ;;
    1) event='{"@timestamp":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'","event":{"kind":"event","category":["file"],"type":["access"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"IAA-LINUX01"},"file":{"path":"'"$file"'"},"message":"File opened: '"$file"'"}' ;;
    2) event='{"@timestamp":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'","event":{"kind":"event","category":["network"],"type":["connection","start"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"IAA-LINUX01"},"destination":{"domain":"'"$site"'"},"message":"HTTP GET https://'"$site"'/ by '"$user"'"}' ;;
    3) event='{"@timestamp":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'","event":{"kind":"event","category":["process"],"type":["start"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"IAA-LINUX01"},"process":{"name":"'"$proc"'"},"message":"Process started: '"$proc"' by '"$user"'"}' ;;
  esac
  echo "$event" >> "$LOG"
  sleep $((3 + RANDOM % 5))
done

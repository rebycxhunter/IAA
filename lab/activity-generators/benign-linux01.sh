#!/usr/bin/env bash
# Benign activity generator for IAA-LINUX01.
# Appends NDJSON telemetry events to /var/log/iaa/linux01.log, which Filebeat
# ships to Logstash on IAA-ELK01. Simulates ordinary employee workstation activity:
# mostly successful SSH logins from lab-internal sources, occasional failures,
# plus file, web, and process events.
set -u

LOG=/var/log/iaa/linux01.log
HOST=IAA-LINUX01
HOST_IP=192.168.50.11
USERS=(j.alvarez m.okafor s.reyes t.nguyen)
# Lab-internal source addresses (other endpoints + LAB01 gateway) for benign logins
SOURCES=("192.168.50.10" "192.168.50.12" "192.168.50.13" "192.168.50.1")
FILES=("/home/j.alvarez/report.docx" "/home/m.okafor/data.csv" "/home/s.reyes/notes.txt" "/var/log/syslog" "/home/t.nguyen/budget.xlsx")
SITES=("intranet.iaa.internal" "wiki.iaa.internal" "mail.iaa.internal" "www.example.org")
PROCS=("bash" "vim" "firefox" "python3" "curl")

ts() { date -u +%Y-%m-%dT%H:%M:%SZ; }

mkdir -p /var/log/iaa

while true; do
  user=${USERS[$((RANDOM % ${#USERS[@]}))]}
  case $((RANDOM % 6)) in
    0|1|2)
      # SSH login: ~25% failure, rest success, always from a lab-internal source
      src=${SOURCES[$((RANDOM % ${#SOURCES[@]}))]}
      sport=$((20000 + RANDOM % 40000))
      if [ $((RANDOM % 4)) -eq 0 ]; then
        outcome=failure
        msg="Failed password for $user from $src port $sport ssh2"
      else
        outcome=success
        msg="Accepted password for $user from $src port $sport ssh2"
      fi
      event='{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["authentication"],"type":["start","end"],"outcome":"'"$outcome"'","action":"ssh-login"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"source":{"ip":"'"$src"'","port":'"$sport"'},"destination":{"ip":"'"$HOST_IP"'","port":22},"log":{"file":{"path":"/var/log/auth.log"}},"message":"'"$msg"'"}'
      ;;
    3)
      file=${FILES[$((RANDOM % ${#FILES[@]}))]}
      event='{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["file"],"type":["access"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"file":{"path":"'"$file"'"},"message":"File opened: '"$file"'"}'
      ;;
    4)
      site=${SITES[$((RANDOM % ${#SITES[@]}))]}
      src=${SOURCES[$((RANDOM % ${#SOURCES[@]}))]}
      event='{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["network"],"type":["connection","start"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"source":{"ip":"'"$src"'"},"destination":{"domain":"'"$site"'","port":443},"network":{"protocol":"https"},"message":"HTTP GET https://'"$site"'/ by '"$user"'"}'
      ;;
    5)
      proc=${PROCS[$((RANDOM % ${#PROCS[@]}))]}
      event='{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["process"],"type":["start"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"process":{"name":"'"$proc"'","parent":{"name":"bash"}},"message":"Process started: '"$proc"' by '"$user"'"}'
      ;;
  esac
  echo "$event" >> "$LOG"
  sleep $((3 + RANDOM % 5))
done

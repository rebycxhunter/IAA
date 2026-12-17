#!/usr/bin/env bash
# Generic benign activity generator for IAA endpoint containers.
# Usage: benign-endpoint.sh <linux|windows>
# Appends NDJSON telemetry to /var/log/iaa/<hostname>.log (shared iaa_logs volume,
# shipped by Filebeat to Logstash on IAA-ELK01).
set -u

PROFILE=${1:-linux}
HOST=$(hostname)
HOST_IP=$(hostname -i 2>/dev/null || hostname -I 2>/dev/null | awk '{print $1}')
LOG=/var/log/iaa/"${HOST,,}".log

USERS=(j.alvarez m.okafor s.reyes t.nguyen p.dubois)
SOURCES=("192.168.50.11" "192.168.50.12" "192.168.50.13" "192.168.50.1")
FILES=("/home/user/report.docx" "/home/user/data.csv" "/home/user/notes.txt" "/var/log/syslog" "C:\\Users\\user\\Documents\\budget.xlsx" "C:\\Windows\\System32\\drivers\\etc\\hosts")
SITES=("intranet.iaa.internal" "wiki.iaa.internal" "mail.iaa.internal" "www.example.org")
LINUX_PROCS=("bash" "vim" "firefox" "python3" "curl")
WIN_PROCS=("chrome.exe" "OUTLOOK.EXE" "explorer.exe" "powershell.exe" "svchost.exe" "notepad.exe")

ts() { date -u +%Y-%m-%dT%H:%M:%SZ; }

mkdir -p /var/log/iaa

emit_windows() {
  local user=$1
  case $((RANDOM % 10)) in
    0|1|2|3)
      # 4624: successful logon (interactive / network / remote interactive)
      local ltype=${LOGON_TYPES[$((RANDOM % 3))]}
      local src=${SOURCES[$((RANDOM % ${#SOURCES[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["authentication"],"type":["start","end"],"outcome":"success","code":"4624","action":"logon"},"winlog":{"channel":"Security","provider_name":"Microsoft-Windows-Security-Auditing","event_id":"4624","computer_name":"'"$HOST"'"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"source":{"ip":"'"$src"'"},"logon":{"type":"'"$ltype"'"},"log":{"file":{"path":"Security"}},"message":"An account was successfully logged on: '"$user"' (logon type '"$ltype"') from '"$src"'"}' >> "$LOG"
      ;;
    4)
      # 4625: failed logon
      local src=${SOURCES[$((RANDOM % ${#SOURCES[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["authentication"],"type":["start","end"],"outcome":"failure","code":"4625","action":"logon"},"winlog":{"channel":"Security","provider_name":"Microsoft-Windows-Security-Auditing","event_id":"4625","computer_name":"'"$HOST"'"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"source":{"ip":"'"$src"'"},"logon":{"type":"3"},"log":{"file":{"path":"Security"}},"message":"An account failed to log on: '"$user"' from '"$src"'"}' >> "$LOG"
      ;;
    5)
      # 4672: special privileges assigned to new logon
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["authentication"],"type":["start"],"outcome":"success","code":"4672","action":"special-logon"},"winlog":{"channel":"Security","provider_name":"Microsoft-Windows-Security-Auditing","event_id":"4672","computer_name":"'"$HOST"'"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"log":{"file":{"path":"Security"}},"message":"Special privileges assigned to new logon: '"$user"'"}' >> "$LOG"
      ;;
    6|7|8)
      # 4688: process creation
      local proc=${WIN_PROCS[$((RANDOM % ${#WIN_PROCS[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["process"],"type":["start"],"outcome":"success","code":"4688","action":"process-created"},"winlog":{"channel":"Security","provider_name":"Microsoft-Windows-Security-Auditing","event_id":"4688","computer_name":"'"$HOST"'"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"process":{"name":"'"$proc"'","parent":{"name":"explorer.exe"}},"log":{"file":{"path":"Security"}},"message":"A new process has been created: '"$proc"' by '"$user"'"}' >> "$LOG"
      ;;
    9)
      # 5156/5140-ish file share access via SMB -> use file access event
      local file=${FILES[$((RANDOM % ${#FILES[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["file"],"type":["access"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"file":{"path":"'"$file"'"},"log":{"file":{"path":"Security"}},"message":"File accessed: '"$file"'"}' >> "$LOG"
      ;;
  esac
}

emit_linux() {
  local user=$1
  case $((RANDOM % 6)) in
    0|1|2)
      local src=${SOURCES[$((RANDOM % ${#SOURCES[@]}))]}
      local sport=$((20000 + RANDOM % 40000))
      if [ $((RANDOM % 4)) -eq 0 ]; then
        outcome=failure
        msg="Failed password for $user from $src port $sport ssh2"
      else
        outcome=success
        msg="Accepted password for $user from $src port $sport ssh2"
      fi
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["authentication"],"type":["start","end"],"outcome":"'"$outcome"'","action":"ssh-login"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"source":{"ip":"'"$src"'","port":'"$sport"'},"destination":{"ip":"'"$HOST_IP"'","port":22},"log":{"file":{"path":"/var/log/auth.log"}},"message":"'"$msg"'"}' >> "$LOG"
      ;;
    3)
      local file=${FILES[$((RANDOM % ${#FILES[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["file"],"type":["access"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"file":{"path":"'"$file"'"},"message":"File opened: '"$file"'"}' >> "$LOG"
      ;;
    4)
      local site=${SITES[$((RANDOM % ${#SITES[@]}))]}
      local src=${SOURCES[$((RANDOM % ${#SOURCES[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["network"],"type":["connection","start"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"source":{"ip":"'"$src"'"},"destination":{"domain":"'"$site"'","port":443},"network":{"protocol":"https"},"message":"HTTP GET https://'"$site"'/ by '"$user"'"}' >> "$LOG"
      ;;
    5)
      local proc=${LINUX_PROCS[$((RANDOM % ${#LINUX_PROCS[@]}))]}
      echo '{"@timestamp":"'"$(ts)"'","event":{"kind":"event","category":["process"],"type":["start"],"outcome":"success"},"user":{"name":"'"$user"'"},"host":{"name":"'"$HOST"'","ip":"'"$HOST_IP"'"},"process":{"name":"'"$proc"'","parent":{"name":"bash"}},"message":"Process started: '"$proc"' by '"$user"'"}' >> "$LOG"
      ;;
  esac
}

LOGON_TYPES=(2 3 10)

while true; do
  user=${USERS[$((RANDOM % ${#USERS[@]}))]}
  if [ "$PROFILE" = windows ]; then
    emit_windows "$user"
  else
    emit_linux "$user"
  fi
  sleep $((3 + RANDOM % 5))
done

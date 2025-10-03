#!/usr/bin/env bash
URL="${1:-http://localhost:4499/}"
LOG="/var/log/wisecow-app-health.log"
timestamp(){ date "+%F %T"; }

status_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL" || echo "000")

if [ "$status_code" -ge 200 ] && [ "$status_code" -lt 300 ]; then
  echo "$(timestamp) [UP] $URL returned $status_code" >> "$LOG"
  exit 0
else
  echo "$(timestamp) [DOWN] $URL returned $status_code" >> "$LOG"
  exit 2
fi

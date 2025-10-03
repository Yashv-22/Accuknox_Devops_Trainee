#!/usr/bin/env bash
LOGFILE="/var/log/wisecow-system-monitor.log"
TH_CPU=80
TH_MEM=80
TH_DISK=80
TH_PROCS=300

timestamp() { date "+%F %T"; }
alert() { local level="$1"; shift; echo "$(timestamp) [$level] $*" | tee -a "$LOGFILE"; }

cpu_pct=$(mpstat 1 1 2>/dev/null | awk '/all/ {print 100 - $NF}' | tail -1)
if [ -z "$cpu_pct" ]; then
  cpu_pct=$(top -bn1 | grep "Cpu(s)" | awk -F'id,' '{split($1,pc, ","); sub(".* ", "", pc[length(pc)]); print 100 - pc[length(pc)] }')
fi
cpu_pct=${cpu_pct%.*}
[ "$cpu_pct" -ge "$TH_CPU" ] && alert "ALERT" "CPU usage is high: ${cpu_pct}%"

mem_pct=$(free | awk '/^Mem/ {printf "%.0f", $3/$2 * 100}')
[ "$mem_pct" -ge "$TH_MEM" ] && alert "ALERT" "Memory usage is high: ${mem_pct}%"

disk_pct=$(df -h / | awk 'NR==2 {gsub("%","",$5); print $5}')
[ "$disk_pct" -ge "$TH_DISK" ] && alert "ALERT" "Disk usage is high: ${disk_pct}%"

proc_count=$(ps aux --no-headers | wc -l)
[ "$proc_count" -ge "$TH_PROCS" ] && alert "WARN" "High process count: ${proc_count}"

echo "$(timestamp) [INFO] Checks complete. CPU:${cpu_pct}% MEM:${mem_pct}% DISK:${disk_pct}% PROCS:${proc_count}" >> "$LOGFILE"

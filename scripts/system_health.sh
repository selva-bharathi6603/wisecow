#!/usr/bin/env bash
set -euo pipefail

CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROC_LIMIT=${PROC_LIMIT:-300}
LOG_FILE=${LOG_FILE:-system_health.log}

log() {
  echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE"
}

check() {
  local name=$1 value=$2 limit=$3 unit=$4
  if (( value > limit )); then
    log "ALERT $name is ${value}${unit} (limit ${limit}${unit})"
  else
    log "OK    $name is ${value}${unit}"
  fi
}

cpu_sample() {
  awk '/^cpu / {idle=$5+$6; total=0; for (i=2;i<=9;i++) total+=$i; print total, idle}' /proc/stat
}

read -r t1 i1 <<< "$(cpu_sample)"
sleep 1
read -r t2 i2 <<< "$(cpu_sample)"
cpu=$(( 100 * ((t2 - t1) - (i2 - i1)) / (t2 - t1) ))

mem=$(awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%d", (t-a)*100/t}' /proc/meminfo)
disk=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
procs=$(ps -e --no-headers | wc -l)

check "CPU usage" "$cpu" "$CPU_LIMIT" "%"
check "Memory usage" "$mem" "$MEM_LIMIT" "%"
check "Disk usage (/)" "$disk" "$DISK_LIMIT" "%"
check "Process count" "$procs" "$PROC_LIMIT" ""

echo "Top 5 processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | awk 'NR<=6'

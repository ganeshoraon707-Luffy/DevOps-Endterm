#!/bin/bash

LOG_FILE="/opt/devops-app/logs/monitor.log"
DISK_THRESHOLD=80
MEMORY_THRESHOLD=80
CPU_THRESHOLD=85
HEALTH_URL="http://127.0.0.1/health"

WARNINGS=0

mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" | tee -a "$LOG_FILE"
}

log "========== Monitoring Started =========="

DISK_USAGE=$(df -P /opt/devops-app | awk 'NR==2 {gsub("%","",$5); print $5}')
log "Disk Usage: ${DISK_USAGE}%"

if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
    log "WARNING: High disk usage!"
    WARNINGS=$((WARNINGS + 1))
fi

MEMORY_USAGE=$(awk '/MemTotal/ {total=$2} /MemAvailable/ {available=$2} END {printf "%.0f", ((total-available)/total)*100}' /proc/meminfo)
log "Memory Usage: ${MEMORY_USAGE}%"

if [ "$MEMORY_USAGE" -ge "$MEMORY_THRESHOLD" ]; then
    log "WARNING: High memory usage!"
    WARNINGS=$((WARNINGS + 1))
fi

read cpu user nice system idle iowait irq softirq steal rest < /proc/stat
IDLE1=$((idle + iowait))
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read cpu user nice system idle iowait irq softirq steal rest < /proc/stat
IDLE2=$((idle + iowait))
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))

TOTAL_DIFF=$((TOTAL2 - TOTAL1))
IDLE_DIFF=$((IDLE2 - IDLE1))

if [ "$TOTAL_DIFF" -gt 0 ]; then
    CPU_USAGE=$((100 * (TOTAL_DIFF - IDLE_DIFF) / TOTAL_DIFF))
else
    CPU_USAGE=0
fi

log "CPU Usage: ${CPU_USAGE}%"

if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
    log "WARNING: High CPU usage!"
    WARNINGS=$((WARNINGS + 1))
fi

if curl -fsS --max-time 5 "$HEALTH_URL" >/dev/null; then
    log "Application Health: OK"
else
    log "WARNING: Application health check failed!"
    WARNINGS=$((WARNINGS + 1))
fi

if [ "$WARNINGS" -eq 0 ]; then
    log "RESULT: All monitoring checks passed."
else
    log "RESULT: $WARNINGS warning(s) detected."
fi

log "========== Monitoring Completed =========="

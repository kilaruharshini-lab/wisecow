#!/bin/bash

echo "===== SYSTEM HEALTH REPORT ====="

# CPU usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')

echo "CPU Usage: ${CPU_USAGE}%"
# Memory usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.2f", $3/$2 * 100}')

echo "Memory Usage: ${MEMORY_USAGE}%"
# Disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Disk Usage: ${DISK_USAGE}%"
# Process monitoring
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Running Processes: ${PROCESS_COUNT}"
# Thresholds
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=200

echo ""
echo "===== HEALTH ALERTS ====="

ALERTS=""

if (( $(echo "$CPU_USAGE > $CPU_THRESHOLD" | bc -l) )); then
    ALERTS="${ALERTS}WARNING: High CPU usage!\n"
fi

if (( $(echo "$MEMORY_USAGE > $MEMORY_THRESHOLD" | bc -l) )); then
    ALERTS="${ALERTS}WARNING: High memory usage!\n"
fi

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    ALERTS="${ALERTS}WARNING: High disk usage!\n"
fi
if [ "$PROCESS_COUNT" -gt "$PROCESS_THRESHOLD" ]; then
    ALERTS="${ALERTS}WARNING: High process count!\n"
fi

if [ -z "$ALERTS" ]; then
    echo "System health is normal."
else
    printf "%b" "$ALERTS"
fi
# Log report and alerts
LOG_FILE="system_health.log"

{
    date
    echo "CPU: ${CPU_USAGE}%"
    echo "Memory: ${MEMORY_USAGE}%"
    echo "Disk: ${DISK_USAGE}%"
    echo "Processes: ${PROCESS_COUNT}"
    echo "===== HEALTH ALERTS ====="

    if [ -z "$ALERTS" ]; then
        echo "System health is normal."
    else
        printf "%b" "$ALERTS"
    fi

    echo "-----------------------------"
} | tee -a "$LOG_FILE"
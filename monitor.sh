#!/bin/bash
# =========================================================
# Linux Sysmonitor - Server Health Monitoring & Alert Tool
# Author: <your-name>
# Description: Monitors CPU, Memory, Disk usage and critical
#              services, logs results and sends alerts when
#              thresholds are breached.
# =========================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config.conf"

# Load config
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "Config file not found at $CONFIG_FILE"
    exit 1
fi

# Ensure log directory exists
LOG_DIR=$(dirname "$LOG_FILE")
mkdir -p "$LOG_DIR" 2>/dev/null || LOG_FILE="./sysmonitor.log"

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

log() {
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
    if [ "$VERBOSE" = "true" ]; then
        echo "[$TIMESTAMP] $1"
    fi
}

send_alert() {
    local message="$1"

    # Slack alert
    if [ -n "$SLACK_WEBHOOK_URL" ]; then
        curl -s -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"🚨 SysMonitor Alert: $message\"}" \
            "$SLACK_WEBHOOK_URL" > /dev/null
    fi

    # Email alert
    if [ -n "$ALERT_EMAIL" ] && command -v mail &> /dev/null; then
        echo "$message" | mail -s "🚨 SysMonitor Alert" "$ALERT_EMAIL"
    fi

    log "ALERT SENT: $message"
}

# ---------------- CPU CHECK ----------------
check_cpu() {
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | cut -d. -f1)
    log "CPU Usage: ${CPU_USAGE}%"
    if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
        send_alert "High CPU usage detected: ${CPU_USAGE}% (Threshold: ${CPU_THRESHOLD}%)"
    fi
}

# ---------------- MEMORY CHECK ----------------
check_memory() {
    MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
    log "Memory Usage: ${MEM_USAGE}%"
    if [ "$MEM_USAGE" -ge "$MEM_THRESHOLD" ]; then
        send_alert "High Memory usage detected: ${MEM_USAGE}% (Threshold: ${MEM_THRESHOLD}%)"
    fi
}

# ---------------- DISK CHECK ----------------
check_disk() {
    DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
    log "Disk Usage (/): ${DISK_USAGE}%"
    if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
        send_alert "High Disk usage detected: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"
    fi
}

# ---------------- SERVICE CHECK ----------------
check_services() {
    for service in $SERVICES_TO_CHECK; do
        if systemctl is-active --quiet "$service"; then
            log "Service '$service' is running."
        else
            send_alert "Service '$service' is DOWN!"
        fi
    done
}

# ---------------- MAIN ----------------
main() {
    log "----- Sysmonitor check started -----"
    check_cpu
    check_memory
    check_disk
    check_services
    log "----- Sysmonitor check completed -----"
}

main

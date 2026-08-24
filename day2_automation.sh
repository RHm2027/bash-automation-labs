#!/bin/bash

# 1. Disk Check Function
check_disk() {
    echo "--- Checking Disk Usage ---"
    USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
    if [ "$USAGE" -gt 80 ]; then
        echo "[WARNING] Disk usage is high: ${USAGE}%"
        return 1
    else
        echo "[OK] Disk usage is normal: ${USAGE}%"
        return 0
    fi
}

# 2. Service Health Check Function
check_service() {
    SERVICE="nginx"
    echo "--- Checking Service: $SERVICE ---"
    systemctl is-active --quiet $SERVICE
    if [ $? -eq 0 ]; then
        echo "[OK] $SERVICE is running fine."
        return 0
    else
        echo "[ERROR] $SERVICE is NOT running!"
        return 1
    fi
}

# 3. Log Check Function
check_logs() {
    echo "--- Checking Error Logs ---"
    LOG_FILE="/var/log/nginx/error.log"
    if [ -f "$LOG_FILE" ]; then
        ERROR_COUNT=$(grep -i "error" $LOG_FILE | wc -l)
        echo "[INFO] Total errors found in Nginx log: $ERROR_COUNT"
    else
        echo "[SKIP] Log file not found at $LOG_FILE"
    fi
}

# 4. Backup Function
perform_backup() {
    echo "--- Starting Backup ---"
    SOURCE_DIR="/var/www/site1.local"
    BACKUP_DIR="/tmp/backup_site"
    
    mkdir -p $BACKUP_DIR
    
    if [ -d "$SOURCE_DIR" ]; then
        cp -r $SOURCE_DIR $BACKUP_DIR
        echo "[SUCCESS] Backup completed successfully."
        return 0
    else
        echo "[FAILED] Source directory $SOURCE_DIR does not exist!"
        return 1
    fi
}

# Execution
check_disk
check_service
check_logs
perform_backup

echo "--- All Tasks Executed (Final Exit Code: $?) ---"

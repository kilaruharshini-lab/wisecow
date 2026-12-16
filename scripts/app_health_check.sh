#!/bin/bash

# Application URL
APP_URL="http://host.docker.internal:4499"

# Log file
LOG_FILE="app_health.log"

# Check application response
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$APP_URL")
# Determine application status
if [ "$HTTP_STATUS" -eq 200 ]; then
    STATUS="UP"
else
    STATUS="DOWN"
fi

echo "Application Status: $STATUS"
echo "HTTP Status Code: $HTTP_STATUS"
# Record health check result
{
    echo "Date: $(date)"
    echo "Application URL: $APP_URL"
    echo "Application Status: $STATUS"
    echo "HTTP Status Code: $HTTP_STATUS"
    echo "-----------------------------"
} | tee -a "$LOG_FILE"
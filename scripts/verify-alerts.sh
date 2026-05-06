#!/bin/bash
#
# Simple Alert Verification Script
# Shows what's currently being detected by Wazuh
#

echo "=========================================="
echo "  Wazuh Alert Verification"
echo "=========================================="
echo ""

echo "[1] Agent Status:"
docker exec wazuh-manager /var/ossec/bin/agent_control -l | grep -E "ID:|Name:|Active"

echo ""
echo "[2] Recent Alert Summary (Last 50 alerts):"
docker exec wazuh-manager tail -50 /var/ossec/logs/alerts/alerts.log | grep "Rule:" | awk -F'->' '{print $2}' | sort | uniq -c | sort -rn

echo ""
echo "[3] Alert Levels Detected:"
docker exec wazuh-manager tail -100 /var/ossec/logs/alerts/alerts.log | grep "level" | grep -oP 'level \d+' | sort | uniq -c

echo ""
echo "[4] Most Recent Alerts (last 10):"
docker exec wazuh-manager tail -100 /var/ossec/logs/alerts/alerts.log | grep -A 1 "Rule:" | grep -v "^--$" | tail -20

echo ""
echo "[5] Checking Alert Log Size:"
docker exec wazuh-manager ls -lh /var/ossec/logs/alerts/alerts.log

echo ""
echo "[6] Total Alerts Today:"
ALERT_COUNT=$(docker exec wazuh-manager wc -l < /var/ossec/logs/alerts/alerts.log)
echo "Total alert lines: $ALERT_COUNT"

echo ""
echo "=========================================="
echo "  Access Dashboard to See Alerts"
echo "=========================================="
echo ""
echo "URL: https://localhost:443"
echo "Login: admin / admin"
echo ""
echo "Navigate to: Security events → Events"
echo ""
echo "You should see alerts for:"
echo "  • Agent start/stop events"
echo "  • Host-based anomaly detection (rootcheck)"
echo "  • Security Configuration Assessment (SCA)"
echo "  • Any file integrity monitoring events"
echo ""

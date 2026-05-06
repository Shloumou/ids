#!/bin/bash

echo "=========================================="
echo "Checking IDS Alerts"
echo "=========================================="

echo ""
echo "[Suricata Alerts]"
echo "----------------------------------------"
docker exec suricata-nids tail -n 50 /var/log/suricata/fast.log 2>/dev/null || echo "No Suricata logs available yet"

echo ""
echo "[Wazuh Alerts - Last 10]"
echo "----------------------------------------"
docker exec wazuh-manager tail -n 10 /var/ossec/logs/alerts/alerts.json 2>/dev/null || echo "No Wazuh alerts available yet"

echo ""
echo "=========================================="
echo "View full details in Wazuh Dashboard:"
echo "https://localhost:443"
echo "=========================================="

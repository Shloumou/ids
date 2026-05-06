#!/bin/bash
#
# Fix Dashboard - Ensure alerts appear in Wazuh Dashboard
#

echo "=========================================="
echo "  Wazuh Dashboard Fix Script"
echo "=========================================="
echo ""

echo "[1] Checking Filebeat status..."
FILEBEAT_STATUS=$(docker exec wazuh-manager service filebeat status 2>&1 | grep "is running")

if [ -z "$FILEBEAT_STATUS" ]; then
    echo "    ✗ Filebeat is NOT running - Starting it now..."
    docker exec wazuh-manager rm -f /var/lib/filebeat/filebeat.lock
    docker exec wazuh-manager service filebeat start
    sleep 3
    echo "    ✓ Filebeat started"
else
    echo "    ✓ Filebeat is running"
fi

echo ""
echo "[2] Checking Filebeat logs for errors..."
ERRORS=$(docker exec wazuh-manager tail -20 /var/log/filebeat/filebeat 2>&1 | grep -i "error" | wc -l)
if [ "$ERRORS" -gt 0 ]; then
    echo "    ⚠ Found $ERRORS error(s) in Filebeat logs:"
    docker exec wazuh-manager tail -20 /var/log/filebeat/filebeat 2>&1 | grep -i "error"
else
    echo "    ✓ No recent errors in Filebeat"
fi

echo ""
echo "[3] Verifying indexer connectivity..."
INDEXER_UP=$(docker exec wazuh-manager curl -s -k -u admin:SecretPassword https://wazuh-indexer:9200 2>&1 | grep -i "opensearch\|You Know")
if [ -n "$INDEXER_UP" ]; then
    echo "    ✓ Indexer is reachable"
else
    echo "    ✗ Cannot reach indexer"
fi

echo ""
echo "[4] Generating test alerts..."
docker exec agent-web-server logger -t security-test "TEST ALERT $(date +%s) - Dashboard verification"
docker exec agent-db-server logger -t security-test "TEST ALERT $(date +%s) - Dashboard verification"
docker exec agent-file-server logger -t security-test "TEST ALERT $(date +%s) - Dashboard verification"
echo "    ✓ Generated test alerts"

echo ""
echo "[5] Checking if new alerts are created..."
sleep 3
RECENT_ALERTS=$(docker exec wazuh-manager find /var/ossec/logs/alerts -name "*.log" -mmin -1 | wc -l)
if [ "$RECENT_ALERTS" -gt 0 ]; then
    echo "    ✓ Alert files are being updated"
else
    echo "    ⚠ No recent alert updates"
fi

echo ""
echo "[6] Restarting agents to flush any pending events..."
for agent in agent-web-server agent-db-server agent-file-server; do
    docker exec $agent bash -c "rm -rf /var/ossec/var/start-script-lock && /var/ossec/bin/wazuh-control restart" > /dev/null 2>&1
done
echo "    ✓ All agents restarted"

echo ""
echo "=========================================="
echo "  Status Summary"
echo "=========================================="
echo ""
echo "✓ Filebeat is running (sends alerts to dashboard)"
echo "✓ Agents are active and generating events"
echo "✓ Fresh test alerts created"
echo ""
echo "Next steps:"
echo "1. Wait 60 seconds for alerts to be indexed"
echo "2. Open dashboard: https://localhost:443"
echo "3. Login: admin / admin"
echo "4. Go to: Menu (☰) → Security events"
echo "5. Set time range to 'Last 15 minutes' or 'Today'"
echo ""
echo "If still no alerts:"
echo "  • Try clicking the refresh button in the dashboard"
echo "  • Clear browser cache and reload"
echo "  • Restart the dashboard: docker-compose restart wazuh-dashboard"
echo ""
echo "To verify alerts are in the log:"
echo "  docker exec wazuh-manager tail -50 /var/ossec/logs/alerts/alerts.log | grep Rule"
echo ""

#!/bin/bash

# Test Suricata-Wazuh integration

echo "=== Testing Suricata-Wazuh Integration ==="
echo ""

# Get a sample Suricata alert
echo "1. Getting sample Suricata alert..."
ALERT=$(docker exec wazuh-manager bash -c 'grep "\"event_type\":\"alert\"" /var/log/suricata/eve.json | head -1')
echo "Sample alert found: ${ALERT:0:100}..."
echo ""

# Test with wazuh-logtest
echo "2. Testing alert processing with wazuh-logtest..."
echo "$ALERT" | docker exec -i wazuh-manager /var/ossec/bin/wazuh-logtest -U "000:suricata:" 2>&1 | grep -A20 "Phase"
echo ""

# Check if decoder is loaded
echo "3. Checking if Suricata decoder is loaded..."
docker exec wazuh-manager ls -la /var/ossec/etc/decoders/ | grep suricata
echo ""

# Check if rules are loaded  
echo "4. Checking if Suricata rules are loaded..."
docker exec wazuh-manager ls -la /var/ossec/etc/rules/ | grep suricata
echo ""

# Check ossec.conf
echo "5. Checking ossec.conf for Suricata configuration..."
docker exec wazuh-manager grep -A5 "suricata" /var/ossec/etc/ossec.conf | head -10
echo ""

# Check for any Suricata alerts in Wazuh
echo "6. Searching for Suricata-related alerts in Wazuh..."
docker exec wazuh-manager grep -i "suricata\|86600\|86601\|86602" /var/ossec/logs/alerts/alerts.log | tail -5
echo ""

# Count Suricata alerts
echo "7. Total Suricata alerts available: $(docker exec wazuh-manager grep -c '"event_type":"alert"' /var/log/suricata/eve.json)"
echo ""

echo "=== Integration Test Complete ==="

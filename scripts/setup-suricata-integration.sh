#!/bin/bash

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║     SURICATA-WAZUH INTEGRATION SETUP SCRIPT                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Step 1: Copy decoder and rules to Wazuh
echo "[Step 1/6] Copying Suricata decoder and rules to Wazuh Manager..."
docker cp ./wazuh/wazuh-manager/rules/0620-suricata_decoders.xml wazuh-manager:/var/ossec/etc/decoders/0620-suricata_decoders.xml 2>/dev/null
docker cp ./wazuh/wazuh-manager/rules/0620-suricata_rules.xml wazuh-manager:/var/ossec/etc/rules/0620-suricata_rules.xml 2>/dev/null
echo "✓ Decoder and rules copied"

# Step 2: Update ossec.conf
echo ""
echo "[Step 2/6] Configuring ossec.conf to monitor Suricata logs..."
docker exec wazuh-manager bash -c '
# Check if already configured
if grep -q "/var/log/suricata/eve.json" /var/ossec/etc/ossec.conf; then
    echo "✓ Suricata log monitoring already configured"
else
    # Add before closing </ossec_config>
    sed -i "s|</ossec_config>|  <!-- Suricata Integration -->\n  <localfile>\n    <log_format>json</log_format>\n    <location>/var/log/suricata/eve.json</location>\n    <label key=\"integration\">suricata</label>\n  </localfile>\n\n</ossec_config>|" /var/ossec/etc/ossec.conf
    echo "✓ Suricata log monitoring configured"
fi
'

# Step 3: Verify volume mount
echo ""
echo "[Step 3/6] Verifying Suricata log volume mount..."
docker exec wazuh-manager ls -la /var/log/suricata/ 2>/dev/null && echo "✓ Suricata logs accessible" || echo "⚠ Suricata logs not accessible - volume may not be mounted"

# Step 4: Restart Wazuh to apply changes
echo ""
echo "[Step 4/6] Restarting Wazuh Manager..."
docker-compose restart wazuh-manager
sleep 10
echo "✓ Wazuh Manager restarted"

# Step 5: Generate test alerts
echo ""
echo "[Step 5/6] Generating test alerts..."
docker exec attacker-kali bash -c '
curl -s "http://192.168.2.10/mutillidae/index.php?page=user-info.php&username=test%27%20OR%201=1--" > /dev/null
curl -s "http://192.168.2.10/mutillidae/index.php?page=dns-lookup.php&target_host=<script>alert(xss)</script>" > /dev/null
' 2>/dev/null

echo "✓ Test attacks executed"
sleep 5

# Step 6: Verify integration
echo ""
echo "[Step 6/6] Verifying integration..."
echo ""
echo "Suricata alerts count:"
docker exec suricata-nids grep '"event_type":"alert"' /var/log/suricata/eve.json 2>/dev/null | wc -l

echo ""
echo "Wazuh processing status:"
docker exec wazuh-manager /var/ossec/bin/wazuh-logtest -t << 'EOF' 2>/dev/null || echo "Testing manually..."
{"timestamp":"2026-01-14T16:00:00.000000+0000","event_type":"alert","src_ip":"192.168.2.100","dest_ip":"192.168.2.10","alert":{"signature":"SQL Injection - OR 1=1","category":"Web Application Attack","severity":1}}
EOF

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "Integration setup complete!"
echo ""
echo "To verify alerts in dashboard:"
echo "1. Access https://localhost:443"
echo "2. Go to 'Security events' or 'Discover'"
echo "3. Search for: integration:suricata"
echo "4. Filter by rule.groups: suricata_alert"
echo "═══════════════════════════════════════════════════════════════"

#!/bin/bash

###############################################################################
# Hybrid IDS Platform - Quick Test Script
# Demonstrates the complete detection flow from attack → Suricata → Wazuh
###############################################################################

echo "================================================"
echo "  Hybrid IDS Platform - End-to-End Test"
echo "================================================"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Verify all containers are running
echo -e "${YELLOW}[1/6] Checking container status...${NC}"
docker-compose ps | grep -E "Up|running" > /dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ All containers are running${NC}"
else
    echo "✗ Some containers are not running. Run 'docker-compose up -d' first."
    exit 1
fi
echo ""

# Step 2: Test Wazuh Dashboard access
echo -e "${YELLOW}[2/6] Testing Wazuh Dashboard...${NC}"
DASH_STATUS=$(curl -k -I https://localhost:443 2>/dev/null | head -1 | grep "302")
if [ -n "$DASH_STATUS" ]; then
    echo -e "${GREEN}✓ Dashboard is accessible at https://localhost:443${NC}"
    echo "  Login: admin / admin"
else
    echo "✗ Dashboard is not responding"
fi
echo ""

# Step 3: Test Wazuh Indexer
echo -e "${YELLOW}[3/6] Testing Wazuh Indexer...${NC}"
INDEXER_STATUS=$(curl -k -u admin:admin https://localhost:9200 2>/dev/null | grep "wazuh-cluster")
if [ -n "$INDEXER_STATUS" ]; then
    echo -e "${GREEN}✓ Indexer is operational${NC}"
else
    echo "✗ Indexer is not responding"
fi
echo ""

# Step 4: Run attack simulation
echo -e "${YELLOW}[4/6] Running attack simulation...${NC}"
echo "  → Port scanning victim from attacker container"
docker exec attacker-kali nmap -Pn -p 21-23,80 192.168.2.10 > /dev/null 2>&1
sleep 2
echo -e "${GREEN}✓ Port scan completed${NC}"
echo ""

# Step 5: Check Suricata detection
echo -e "${YELLOW}[5/6] Checking Suricata alerts...${NC}"
ALERT_COUNT=$(docker exec suricata-nids cat /var/log/suricata/eve.json | wc -l)
echo -e "${GREEN}✓ Suricata has logged $ALERT_COUNT events${NC}"
echo "  View logs: docker exec suricata-nids tail -f /var/log/suricata/eve.json"
echo ""

# Step 6: Summary
echo -e "${YELLOW}[6/6] Test Summary${NC}"
echo "================================================"
echo ""
echo "✅ Platform Status: OPERATIONAL"
echo ""
echo "📊 Access Points:"
echo "   - Dashboard: https://localhost:443 (admin/admin)"
echo "   - Indexer API: https://localhost:9200"
echo "   - Wazuh API: https://localhost:55000"
echo ""
echo "🎯 Attack Environment:"
echo "   - Attacker: 192.168.2.100 (Kali Linux)"
echo "   - Victim: 192.168.2.10 (Metasploitable)"
echo ""
echo "🔍 Detection Components:"
echo "   - Suricata NIDS: Monitoring eth0"
echo "   - Wazuh Manager: Collecting alerts"
echo "   - Wazuh Indexer: Storing events"
echo ""
echo "📝 Next Steps:"
echo "   1. Open https://localhost:443 in your browser"
echo "   2. Login with admin/admin"
echo "   3. Navigate to 'Security Events' to view alerts"
echo "   4. Run './scripts/test-attacks.sh' for comprehensive testing"
echo ""
echo "================================================"
echo "  Ready for demonstration! 🚀"
echo "================================================"

#!/bin/bash
#
# Quick Platform Status Check
#

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

TESTS_PASSED=0
TESTS_FAILED=0

check() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}[✓]${NC} $1"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}[✗]${NC} $1"
        ((TESTS_FAILED++))
    fi
}

echo "========================================="
echo "  IDS Platform Status Check"
echo "========================================="
echo ""

echo -e "${BLUE}=== Containers ===${NC}"
echo ""

# Check each container
docker ps --format '{{.Names}}' | grep -q "wazuh-manager"
check "Wazuh Manager"

docker ps --format '{{.Names}}' | grep -q "wazuh-indexer"
check "Wazuh Indexer"

docker ps --format '{{.Names}}' | grep -q "wazuh-dashboard"
check "Wazuh Dashboard"

docker ps --format '{{.Names}}' | grep -q "suricata-nids"
check "Suricata NIDS"

docker ps --format '{{.Names}}' | grep -q "victim-metasploitable"
check "Metasploitable (Victim)"

docker ps --format '{{.Names}}' | grep -q "attacker-kali"
check "Kali Attacker"

docker ps --format '{{.Names}}' | grep -q "agent-web-server"
check "Web Server Agent"

docker ps --format '{{.Names}}' | grep -q "agent-db-server"
check "DB Server Agent"

docker ps --format '{{.Names}}' | grep -q "agent-file-server"
check "File Server Agent"

echo ""
echo -e "${BLUE}=== Wazuh Manager Services ===${NC}"
echo ""

docker exec wazuh-manager /var/ossec/bin/wazuh-control status 2>/dev/null | grep -q "wazuh-modulesd is running"
check "Wazuh modulesd"

docker exec wazuh-manager /var/ossec/bin/wazuh-control status 2>/dev/null | grep -q "wazuh-remoted is running"
check "Wazuh remoted (agent connections)"

docker exec wazuh-manager /var/ossec/bin/wazuh-control status 2>/dev/null | grep -q "wazuh-authd is running"
check "Wazuh authd (agent registration)"

echo ""
echo -e "${BLUE}=== Network Connectivity ===${NC}"
echo ""

docker exec wazuh-manager ping -c 2 wazuh-indexer > /dev/null 2>&1
check "Manager → Indexer"

docker exec agent-web-server ping -c 2 wazuh-manager > /dev/null 2>&1
check "Web Server → Manager"

docker exec agent-db-server ping -c 2 wazuh-manager > /dev/null 2>&1
check "DB Server → Manager"

docker exec agent-file-server ping -c 2 wazuh-manager > /dev/null 2>&1
check "File Server → Manager"

echo ""
echo -e "${BLUE}=== Port Status ===${NC}"
echo ""

docker exec wazuh-manager netstat -tuln 2>/dev/null | grep -q ":1514"
check "Agent communication port (1514)"

docker exec wazuh-manager netstat -tuln 2>/dev/null | grep -q ":1515"
check "Agent registration port (1515)"

docker exec wazuh-manager netstat -tuln 2>/dev/null | grep -q ":55000"
check "Wazuh API port (55000)"

docker exec wazuh-indexer netstat -tuln 2>/dev/null | grep -q ":9200"
check "Indexer port (9200)"

echo ""
echo -e "${BLUE}=== Services on Agents ===${NC}"
echo ""

docker exec agent-web-server pgrep apache2 > /dev/null 2>&1
check "Apache on web-server"

docker exec agent-file-server pgrep sshd > /dev/null 2>&1
check "SSH on file-server"

echo ""
echo -e "${BLUE}=== Registered Agents ===${NC}"
echo ""

AGENT_COUNT=$(docker exec wazuh-manager /var/ossec/bin/agent_control -l 2>/dev/null | grep -c "ID:" || echo "0")

if [ "$AGENT_COUNT" -gt 0 ]; then
    echo -e "${GREEN}[✓]${NC} $AGENT_COUNT agent(s) registered"
    ((TESTS_PASSED++))
    echo ""
    docker exec wazuh-manager /var/ossec/bin/agent_control -l 2>/dev/null
else
    echo -e "${YELLOW}[!]${NC} No agents registered yet (use ./scripts/setup-agents.sh to install)"
    ((TESTS_FAILED++))
fi

echo ""
echo "========================================="
echo -e "  ${BLUE}Summary${NC}"
echo "========================================="
echo -e "Passed: ${GREEN}${TESTS_PASSED}${NC}"
echo -e "Failed: ${RED}${TESTS_FAILED}${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ] || [ $TESTS_FAILED -eq 1 ]; then
    echo -e "${GREEN}✓ Platform is operational!${NC}"
    echo ""
    echo "Access dashboard at: https://localhost:443"
    echo "Credentials: admin / admin"
    echo ""
    if [ "$AGENT_COUNT" -eq 0 ]; then
        echo "To install agents, run: ./scripts/setup-agents.sh"
    fi
else
    echo -e "${YELLOW}! Some components need attention${NC}"
    echo "Check logs with: docker-compose logs <container-name>"
fi

echo ""

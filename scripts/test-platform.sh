#!/bin/bash
#
# Comprehensive IDS Platform Test Script
# Tests all agents, connections, and configurations
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_PASSED=0
TESTS_FAILED=0
TOTAL_TESTS=0

# Function to print colored output
print_status() {
    local status=$1
    local message=$2
    
    if [ "$status" = "PASS" ]; then
        echo -e "${GREEN}[✓]${NC} $message"
        ((TESTS_PASSED++))
    elif [ "$status" = "FAIL" ]; then
        echo -e "${RED}[✗]${NC} $message"
        ((TESTS_FAILED++))
    elif [ "$status" = "INFO" ]; then
        echo -e "${BLUE}[i]${NC} $message"
    elif [ "$status" = "WARN" ]; then
        echo -e "${YELLOW}[!]${NC} $message"
    fi
    
    if [ "$status" != "INFO" ]; then
        ((TOTAL_TESTS++))
    fi
}

echo "========================================="
echo "  IDS Platform Test Suite"
echo "========================================="
echo ""

# Test 1: Check if all containers are running
echo -e "${BLUE}=== Testing Container Status ===${NC}"
echo ""

containers=("wazuh-manager" "wazuh-indexer" "wazuh-dashboard" "suricata-nids" "victim-metasploitable" "attacker-kali" "agent-web-server" "agent-db-server" "agent-file-server")

for container in "${containers[@]}"; do
    if docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
        status=$(docker inspect --format='{{.State.Status}}' "$container")
        if [ "$status" = "running" ]; then
            print_status "PASS" "Container $container is running"
        else
            print_status "FAIL" "Container $container exists but status is: $status"
        fi
    else
        print_status "FAIL" "Container $container is not running"
    fi
done

echo ""

# Test 2: Check network connectivity
echo -e "${BLUE}=== Testing Network Connectivity ===${NC}"
echo ""

# Test if wazuh-manager can be reached
if docker exec wazuh-manager ping -c 2 wazuh-indexer > /dev/null 2>&1; then
    print_status "PASS" "Wazuh Manager can reach Indexer"
else
    print_status "FAIL" "Wazuh Manager cannot reach Indexer"
fi

# Test if dashboard can reach manager
if docker exec wazuh-dashboard ping -c 2 wazuh-manager > /dev/null 2>&1; then
    print_status "PASS" "Dashboard can reach Manager"
else
    print_status "FAIL" "Dashboard cannot reach Manager"
fi

# Test if agents can reach manager
if docker exec agent-web-server ping -c 2 wazuh-manager > /dev/null 2>&1; then
    print_status "PASS" "Web Server agent can reach Manager"
else
    print_status "FAIL" "Web Server agent cannot reach Manager"
fi

if docker exec agent-db-server ping -c 2 wazuh-manager > /dev/null 2>&1; then
    print_status "PASS" "DB Server agent can reach Manager"
else
    print_status "FAIL" "DB Server agent cannot reach Manager"
fi

if docker exec agent-file-server ping -c 2 wazuh-manager > /dev/null 2>&1; then
    print_status "PASS" "File Server agent can reach Manager"
else
    print_status "FAIL" "File Server agent cannot reach Manager"
fi

echo ""

# Test 3: Check Wazuh Manager services
echo -e "${BLUE}=== Testing Wazuh Manager Services ===${NC}"
echo ""

# Check if wazuh-manager is running
if docker exec wazuh-manager /var/ossec/bin/wazuh-control status | grep -q "wazuh-modulesd is running"; then
    print_status "PASS" "Wazuh modulesd is running"
else
    print_status "FAIL" "Wazuh modulesd is not running"
fi

if docker exec wazuh-manager /var/ossec/bin/wazuh-control status | grep -q "wazuh-analysisd is running"; then
    print_status "PASS" "Wazuh analysisd is running"
else
    print_status "FAIL" "Wazuh analysisd is not running"
fi

if docker exec wazuh-manager /var/ossec/bin/wazuh-control status | grep -q "wazuh-remoted is running"; then
    print_status "PASS" "Wazuh remoted is running (agent connection daemon)"
else
    print_status "FAIL" "Wazuh remoted is not running"
fi

if docker exec wazuh-manager /var/ossec/bin/wazuh-control status | grep -q "wazuh-authd is running"; then
    print_status "PASS" "Wazuh authd is running (agent registration daemon)"
else
    print_status "FAIL" "Wazuh authd is not running"
fi

echo ""

# Test 4: Check Wazuh API
echo -e "${BLUE}=== Testing Wazuh API ===${NC}"
echo ""

# Wait for API to be ready
sleep 5

# Get auth token
TOKEN=$(docker exec wazuh-manager curl -s -u wazuh-wui:MyS3cr37P450r.*- -k -X GET "https://localhost:55000/security/user/authenticate?raw=true")

if [ ! -z "$TOKEN" ] && [ "$TOKEN" != "Unauthorized" ]; then
    print_status "PASS" "Wazuh API is accessible and authentication works"
    
    # Test API endpoints
    API_RESPONSE=$(docker exec wazuh-manager curl -s -k -X GET "https://localhost:55000/" -H "Authorization: Bearer $TOKEN")
    if echo "$API_RESPONSE" | grep -q "title"; then
        print_status "PASS" "Wazuh API root endpoint responds correctly"
    else
        print_status "FAIL" "Wazuh API root endpoint not responding correctly"
    fi
else
    print_status "FAIL" "Wazuh API authentication failed"
fi

echo ""

# Test 5: Check registered agents
echo -e "${BLUE}=== Testing Agent Registration ===${NC}"
echo ""

# List agents
print_status "INFO" "Checking registered agents..."
AGENTS_OUTPUT=$(docker exec wazuh-manager /var/ossec/bin/agent_control -l 2>/dev/null || echo "")

if [ ! -z "$AGENTS_OUTPUT" ]; then
    echo "$AGENTS_OUTPUT"
    echo ""
    
    AGENT_COUNT=$(echo "$AGENTS_OUTPUT" | grep -c "ID:" || echo "0")
    print_status "INFO" "Total agents registered: $AGENT_COUNT"
    
    if [ "$AGENT_COUNT" -gt 0 ]; then
        print_status "PASS" "At least one agent is registered"
    else
        print_status "WARN" "No agents registered yet (this is expected on first run)"
    fi
else
    print_status "WARN" "Could not retrieve agent list"
fi

echo ""

# Test 6: Check Wazuh Indexer
echo -e "${BLUE}=== Testing Wazuh Indexer ===${NC}"
echo ""

# Check if indexer is responding
INDEXER_HEALTH=$(docker exec wazuh-indexer curl -s -k -u admin:SecretPassword https://localhost:9200/_cluster/health 2>/dev/null || echo "")

if [ ! -z "$INDEXER_HEALTH" ] && echo "$INDEXER_HEALTH" | grep -q "status"; then
    print_status "PASS" "Wazuh Indexer is responding"
    
    STATUS=$(echo "$INDEXER_HEALTH" | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
    if [ "$STATUS" = "green" ] || [ "$STATUS" = "yellow" ]; then
        print_status "PASS" "Indexer cluster health is: $STATUS"
    else
        print_status "FAIL" "Indexer cluster health is: $STATUS"
    fi
else
    print_status "FAIL" "Wazuh Indexer is not responding"
fi

echo ""

# Test 7: Check Wazuh Dashboard
echo -e "${BLUE}=== Testing Wazuh Dashboard ===${NC}"
echo ""

# Check if dashboard is accessible
DASHBOARD_RESPONSE=$(docker exec wazuh-dashboard curl -s -o /dev/null -w "%{http_code}" http://localhost:5601/app/wazuh 2>/dev/null || echo "000")

if [ "$DASHBOARD_RESPONSE" = "200" ] || [ "$DASHBOARD_RESPONSE" = "302" ]; then
    print_status "PASS" "Wazuh Dashboard is accessible (HTTP $DASHBOARD_RESPONSE)"
else
    print_status "WARN" "Wazuh Dashboard returned HTTP $DASHBOARD_RESPONSE (may need time to start)"
fi

echo ""

# Test 8: Check Suricata
echo -e "${BLUE}=== Testing Suricata IDS ===${NC}"
echo ""

if docker exec suricata-nids pgrep suricata > /dev/null 2>&1; then
    print_status "PASS" "Suricata process is running"
else
    print_status "FAIL" "Suricata process is not running"
fi

# Check if Suricata is logging
if docker exec suricata-nids ls /var/log/suricata/eve.json > /dev/null 2>&1; then
    print_status "PASS" "Suricata eve.json log file exists"
else
    print_status "FAIL" "Suricata eve.json log file not found"
fi

echo ""

# Test 9: Check services on agent containers
echo -e "${BLUE}=== Testing Agent Services ===${NC}"
echo ""

# Check Apache on web-server
if docker exec agent-web-server pgrep apache2 > /dev/null 2>&1; then
    print_status "PASS" "Apache is running on web-server"
else
    print_status "WARN" "Apache is not running on web-server"
fi

# Check MySQL on db-server
if docker exec agent-db-server pgrep mysqld > /dev/null 2>&1; then
    print_status "PASS" "MySQL is running on db-server"
else
    print_status "WARN" "MySQL is not running on db-server (may need manual start)"
fi

# Check SSH on file-server
if docker exec agent-file-server pgrep sshd > /dev/null 2>&1; then
    print_status "PASS" "SSH is running on file-server"
else
    print_status "WARN" "SSH is not running on file-server"
fi

echo ""

# Test 10: Check port accessibility
echo -e "${BLUE}=== Testing Port Accessibility ===${NC}"
echo ""

# Check Wazuh Manager ports
if docker exec wazuh-manager netstat -tuln 2>/dev/null | grep -q ":1514"; then
    print_status "PASS" "Wazuh agent port 1514 is listening"
else
    print_status "FAIL" "Wazuh agent port 1514 is not listening"
fi

if docker exec wazuh-manager netstat -tuln 2>/dev/null | grep -q ":1515"; then
    print_status "PASS" "Wazuh registration port 1515 is listening"
else
    print_status "FAIL" "Wazuh registration port 1515 is not listening"
fi

if docker exec wazuh-manager netstat -tuln 2>/dev/null | grep -q ":55000"; then
    print_status "PASS" "Wazuh API port 55000 is listening"
else
    print_status "FAIL" "Wazuh API port 55000 is not listening"
fi

# Check Indexer port
if docker exec wazuh-indexer netstat -tuln 2>/dev/null | grep -q ":9200"; then
    print_status "PASS" "Wazuh Indexer port 9200 is listening"
else
    print_status "FAIL" "Wazuh Indexer port 9200 is not listening"
fi

echo ""

# Test 11: Check logs
echo -e "${BLUE}=== Testing Log Files ===${NC}"
echo ""

# Check Wazuh Manager logs
if docker exec wazuh-manager test -f /var/ossec/logs/ossec.log; then
    print_status "PASS" "Wazuh Manager log file exists"
    
    ERRORS=$(docker exec wazuh-manager grep -i "error" /var/ossec/logs/ossec.log 2>/dev/null | tail -5 || echo "")
    if [ ! -z "$ERRORS" ]; then
        print_status "WARN" "Recent errors found in Wazuh logs:"
        echo "$ERRORS"
    fi
else
    print_status "FAIL" "Wazuh Manager log file not found"
fi

echo ""

# Final summary
echo "========================================="
echo -e "  ${BLUE}Test Summary${NC}"
echo "========================================="
echo -e "Total Tests: ${TOTAL_TESTS}"
echo -e "Passed: ${GREEN}${TESTS_PASSED}${NC}"
echo -e "Failed: ${RED}${TESTS_FAILED}${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
    echo ""
    echo "Your IDS platform is configured correctly."
    echo "Access the dashboard at: https://localhost:443"
    echo "Default credentials: admin / admin"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    echo ""
    echo "Please review the failed tests above and check:"
    echo "  1. All containers are running: docker-compose ps"
    echo "  2. Container logs: docker-compose logs <container-name>"
    echo "  3. Network configuration: docker network inspect hybrid-ids-platform_ids-network"
    exit 1
fi

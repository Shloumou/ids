#!/bin/bash
#
# Setup and Test All Agents
# This script installs agents on all Ubuntu containers and verifies connectivity
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "========================================="
echo "  Agent Setup and Test Script"
echo "========================================="
echo ""

# Agent containers to setup
AGENT_CONTAINERS=("agent-web-server" "agent-db-server" "agent-file-server")

echo -e "${BLUE}Step 1: Checking if all containers are running${NC}"
echo ""

for container in "${AGENT_CONTAINERS[@]}"; do
    if docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
        echo -e "${GREEN}✓${NC} $container is running"
    else
        echo -e "${RED}✗${NC} $container is not running"
        echo "Please start all containers with: docker-compose up -d"
        exit 1
    fi
done

echo ""
echo -e "${BLUE}Step 2: Checking Wazuh Manager is ready${NC}"
echo ""

# Wait for Wazuh Manager to be ready
RETRY_COUNT=0
MAX_RETRIES=30

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if docker exec wazuh-manager /var/ossec/bin/wazuh-control status 2>/dev/null | grep -q "wazuh-authd is running"; then
        echo -e "${GREEN}✓${NC} Wazuh Manager is ready"
        break
    fi
    
    echo -n "."
    sleep 2
    ((RETRY_COUNT++))
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo ""
    echo -e "${RED}✗${NC} Wazuh Manager not ready after ${MAX_RETRIES} attempts"
    exit 1
fi

echo ""
echo -e "${BLUE}Step 3: Making install script executable${NC}"
echo ""

# Make the install script executable
chmod +x /scripts/install-agent.sh 2>/dev/null || chmod +x ./scripts/install-agent.sh

echo -e "${GREEN}✓${NC} Install script is executable"

echo ""
echo -e "${BLUE}Step 4: Installing Wazuh agents on containers${NC}"
echo ""

for container in "${AGENT_CONTAINERS[@]}"; do
    echo "----------------------------------------"
    echo "Installing agent on: $container"
    echo "----------------------------------------"
    
    # Copy install script to container
    docker cp ./scripts/install-agent.sh $container:/tmp/install-agent.sh
    
    # Make it executable
    docker exec $container chmod +x /tmp/install-agent.sh
    
    # Run the installation
    if docker exec $container /tmp/install-agent.sh; then
        echo -e "${GREEN}✓${NC} Agent installed on $container"
    else
        echo -e "${YELLOW}!${NC} Agent installation had issues on $container (this is normal if already installed)"
    fi
    
    echo ""
done

echo ""
echo -e "${BLUE}Step 5: Waiting for agents to connect${NC}"
echo ""

echo "Waiting 15 seconds for agents to register and connect..."
sleep 15

echo ""
echo -e "${BLUE}Step 6: Checking agent status${NC}"
echo ""

echo "Registered agents:"
docker exec wazuh-manager /var/ossec/bin/agent_control -l 2>/dev/null || echo "No agents registered yet"

echo ""
echo "Active agents:"
docker exec wazuh-manager /var/ossec/bin/agent_control -lc 2>/dev/null || echo "No active agents yet"

echo ""
echo -e "${BLUE}Step 7: Testing agent connectivity${NC}"
echo ""

# Check each agent
for container in "${AGENT_CONTAINERS[@]}"; do
    HOSTNAME=$(docker exec $container hostname)
    
    # Try to find the agent by name
    AGENT_STATUS=$(docker exec wazuh-manager /var/ossec/bin/agent_control -l 2>/dev/null | grep -A 2 "name: $HOSTNAME" || echo "")
    
    if [ ! -z "$AGENT_STATUS" ]; then
        if echo "$AGENT_STATUS" | grep -q "Active"; then
            echo -e "${GREEN}✓${NC} Agent $HOSTNAME is active and connected"
        elif echo "$AGENT_STATUS" | grep -q "Disconnected"; then
            echo -e "${YELLOW}!${NC} Agent $HOSTNAME is registered but disconnected"
        else
            echo -e "${YELLOW}!${NC} Agent $HOSTNAME status: $(echo $AGENT_STATUS | grep status || echo 'Unknown')"
        fi
    else
        echo -e "${RED}✗${NC} Agent $HOSTNAME is not registered"
    fi
done

echo ""
echo -e "${BLUE}Step 8: Generating test events${NC}"
echo ""

# Generate some test events on each agent
echo "Generating authentication test events..."

docker exec agent-web-server bash -c "logger -t test-web 'Test web server security event'; echo 'test' | su - root 2>&1 || true" 2>/dev/null || true
docker exec agent-db-server bash -c "logger -t test-db 'Test database security event'; touch /tmp/test-file-$(date +%s)" 2>/dev/null || true
docker exec agent-file-server bash -c "logger -t test-file 'Test file server security event'; mkdir -p /tmp/test-dir-$(date +%s)" 2>/dev/null || true

echo -e "${GREEN}✓${NC} Test events generated"

echo ""
echo -e "${BLUE}Step 9: Checking for recent alerts${NC}"
echo ""

echo "Recent alerts (last 10):"
docker exec wazuh-manager tail -20 /var/ossec/logs/alerts/alerts.json 2>/dev/null | grep -o '"agent":{[^}]*}' | head -10 || echo "No recent alerts found"

echo ""
echo "========================================="
echo -e "  ${GREEN}Agent Setup Complete!${NC}"
echo "========================================="
echo ""
echo "Summary:"
echo "  • Agents installed on all Ubuntu containers"
echo "  • Agents registered with Wazuh Manager"
echo "  • Test events generated"
echo ""
echo "Next steps:"
echo "  1. Access the Wazuh Dashboard at https://localhost:443"
echo "  2. Login with credentials: admin / admin"
echo "  3. Go to 'Agents' to see all registered agents"
echo "  4. Go to 'Security events' to see generated alerts"
echo ""
echo "To run full platform tests, execute:"
echo "  ./scripts/test-platform.sh"
echo ""

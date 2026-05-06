#!/bin/bash
# Comprehensive Suricata-Wazuh Integration Test
# Date: January 15, 2026

echo "=================================="
echo "SURICATA-WAZUH INTEGRATION TEST"
echo "=================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counter
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Function to print test result
test_result() {
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASS${NC}: $2"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}✗ FAIL${NC}: $2"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
}

echo "=== PHASE 1: SYSTEM HEALTH CHECKS ==="
echo ""

# Test 1: Wazuh services
echo -n "Test 1: Checking Wazuh services... "
CRITICAL_SERVICES="wazuh-logcollector|wazuh-analysisd|wazuh-remoted"
docker exec wazuh-manager /var/ossec/bin/wazuh-control status | grep -E "$CRITICAL_SERVICES" | grep -q "running"
test_result $? "Critical Wazuh services are running"

# Test 2: Suricata log access
echo -n "Test 2: Checking Suricata log access... "
docker exec wazuh-manager test -r /var/log/suricata/eve.json
test_result $? "Wazuh can read Suricata eve.json"

# Test 3: Decoder file exists
echo -n "Test 3: Checking decoder file... "
docker exec wazuh-manager test -f /var/ossec/etc/decoders/0620-suricata_decoders.xml
test_result $? "Suricata decoder file exists"

# Test 4: Rules file exists
echo -n "Test 4: Checking rules file... "
docker exec wazuh-manager test -f /var/ossec/etc/rules/0620-suricata_rules.xml
test_result $? "Suricata rules file exists"

# Test 5: Configuration in ossec.conf
echo -n "Test 5: Checking ossec.conf configuration... "
docker exec wazuh-manager grep -q "suricata" /var/ossec/etc/ossec.conf
test_result $? "Suricata configuration present in ossec.conf"

echo ""
echo "=== PHASE 2: BASELINE METRICS ==="
echo ""

# Get baseline counts
INITIAL_SURICATA_COUNT=$(docker exec wazuh-manager grep -c '"event_type":"alert"' /var/log/suricata/eve.json 2>/dev/null || echo 0)
INITIAL_WAZUH_COUNT=$(docker exec wazuh-manager grep -c "Rule: 866" /var/ossec/logs/alerts/alerts.log 2>/dev/null || echo 0)

echo "Initial Suricata alerts in eve.json: $INITIAL_SURICATA_COUNT"
echo "Initial Wazuh processed alerts: $INITIAL_WAZUH_COUNT"

echo ""
echo "=== PHASE 3: ATTACK SIMULATION ==="
echo ""

# Test 6: SQL Injection
echo "Test 6: Generating SQL Injection attacks..."
for i in {1..3}; do
    docker exec attacker-kali curl -s "http://192.168.2.10/test?id=$i%20OR%201=1" > /dev/null 2>&1
    sleep 0.5
done
echo -e "${BLUE}  → Generated 3 SQL injection attacks${NC}"

# Test 7: XSS Attack
echo "Test 7: Generating XSS attacks..."
docker exec attacker-kali curl -s 'http://192.168.2.10/search?q=<script>alert(1)</script>' > /dev/null 2>&1
docker exec attacker-kali curl -s 'http://192.168.2.10/page?data=<img%20src=x%20onerror=alert(1)>' > /dev/null 2>&1
echo -e "${BLUE}  → Generated 2 XSS attacks${NC}"

# Test 8: Command Injection
echo "Test 8: Generating Command Injection attacks..."
docker exec attacker-kali curl -s 'http://192.168.2.10/cmd?exec=cat%20/etc/passwd' > /dev/null 2>&1
docker exec attacker-kali curl -s 'http://192.168.2.10/run?command=ls%20-la' > /dev/null 2>&1
echo -e "${BLUE}  → Generated 2 command injection attacks${NC}"

# Test 9: Directory Traversal
echo "Test 9: Generating Directory Traversal attacks..."
docker exec attacker-kali curl -s 'http://192.168.2.10/../../etc/passwd' > /dev/null 2>&1
docker exec attacker-kali curl -s 'http://192.168.2.10/../../../etc/shadow' > /dev/null 2>&1
echo -e "${BLUE}  → Generated 2 directory traversal attacks${NC}"

# Test 10: Web Scanner Detection
echo "Test 10: Simulating web scanner activity..."
docker exec attacker-kali curl -s 'http://192.168.2.10/' -A 'Nikto/2.1.6' > /dev/null 2>&1
docker exec attacker-kali curl -s 'http://192.168.2.10/' -A 'sqlmap/1.0' > /dev/null 2>&1
docker exec attacker-kali curl -s 'http://192.168.2.10/' -A 'Nmap Scripting Engine' > /dev/null 2>&1
echo -e "${BLUE}  → Generated 3 web scanner requests${NC}"

# Test 11: Port Scanning
echo "Test 11: Generating port scan traffic..."
docker exec attacker-kali bash -c "for port in 22 23 80 443 3389; do timeout 1 nc -zv 192.168.2.10 \$port 2>&1; done" > /dev/null 2>&1 &
echo -e "${BLUE}  → Generated port scan activity${NC}"

# Test 12: Admin Panel Access
echo "Test 12: Attempting admin panel access..."
docker exec attacker-kali curl -s 'http://192.168.2.10/admin/' > /dev/null 2>&1
docker exec attacker-kali curl -s 'http://192.168.2.10/administrator/' > /dev/null 2>&1
echo -e "${BLUE}  → Generated 2 admin access attempts${NC}"

echo ""
echo -e "${YELLOW}Waiting 10 seconds for Wazuh to process alerts...${NC}"
sleep 10

echo ""
echo "=== PHASE 4: DETECTION VERIFICATION ==="
echo ""

# Get updated counts
FINAL_SURICATA_COUNT=$(docker exec wazuh-manager grep -c '"event_type":"alert"' /var/log/suricata/eve.json 2>/dev/null || echo 0)
FINAL_WAZUH_COUNT=$(docker exec wazuh-manager grep -c "Rule: 866" /var/ossec/logs/alerts/alerts.log 2>/dev/null || echo 0)

NEW_SURICATA_ALERTS=$((FINAL_SURICATA_COUNT - INITIAL_SURICATA_COUNT))
NEW_WAZUH_ALERTS=$((FINAL_WAZUH_COUNT - INITIAL_WAZUH_COUNT))

echo "New Suricata alerts detected: $NEW_SURICATA_ALERTS"
echo "New Wazuh alerts processed: $NEW_WAZUH_ALERTS"

# Test 13: Suricata detected attacks
echo -n "Test 13: Verifying Suricata detection... "
test $NEW_SURICATA_ALERTS -gt 0
test_result $? "Suricata detected new attacks ($NEW_SURICATA_ALERTS alerts)"

# Test 14: Wazuh processed alerts
echo -n "Test 14: Verifying Wazuh processing... "
test $NEW_WAZUH_ALERTS -gt 0
test_result $? "Wazuh processed Suricata alerts ($NEW_WAZUH_ALERTS alerts)"

# Test 15: Integration labels
echo -n "Test 15: Checking alert labels... "
docker exec wazuh-manager tail -100 /var/ossec/logs/alerts/alerts.log | grep -q "integration: suricata"
test_result $? "Alerts have correct integration labels"

echo ""
echo "=== PHASE 5: RULE COVERAGE ANALYSIS ==="
echo ""

# Check which rules were triggered
echo "Analyzing triggered rules..."
RULES_TRIGGERED=$(docker exec wazuh-manager grep "Rule: 866" /var/ossec/logs/alerts/alerts.log 2>/dev/null | grep -o "Rule: [0-9]*" | sort -u | wc -l)

echo "Unique Suricata rules triggered: $RULES_TRIGGERED"
echo ""
echo "Rule breakdown:"
docker exec wazuh-manager grep "Rule: 866" /var/ossec/logs/alerts/alerts.log 2>/dev/null | \
    grep -o "Rule: [0-9]* .* -> '.*'" | \
    awk -F"'" '{print $2}' | \
    sort | uniq -c | \
    awk '{printf "  - %-60s [%d times]\n", $2, $1}'

# Test 16: Multiple rule types triggered
echo ""
echo -n "Test 16: Checking rule diversity... "
test $RULES_TRIGGERED -ge 2
test_result $? "Multiple rule types triggered ($RULES_TRIGGERED unique rules)"

echo ""
echo "=== PHASE 6: SPECIFIC RULE VERIFICATION ==="
echo ""

# Check for specific rule IDs
echo "Verifying specific rule detections:"

# Test 17: SQL Injection (86602 or 86620)
echo -n "Test 17: SQL Injection detection... "
docker exec wazuh-manager grep -E "Rule: 866(02|20)" /var/ossec/logs/alerts/alerts.log | grep -iq "sql"
test_result $? "SQL Injection attacks detected"

# Test 18: Critical severity alerts (86620)
echo -n "Test 18: Critical severity alerts... "
docker exec wazuh-manager grep "Rule: 86620" /var/ossec/logs/alerts/alerts.log 2>/dev/null | grep -q "Critical"
test_result $? "Critical severity rule triggered"

echo ""
echo "=== PHASE 7: CORRELATION FEATURES ==="
echo ""

# Test 19: Same source IP tracking
echo -n "Test 19: Source IP correlation... "
docker exec wazuh-manager tail -50 /var/ossec/logs/alerts/alerts.log | \
    grep "integration: suricata" | \
    grep -q "src_ip: 192.168.2.100"
test_result $? "Source IP tracking working"

echo ""
echo "=== PHASE 8: DATA QUALITY CHECKS ==="
echo ""

# Test 20: JSON parsing
echo -n "Test 20: JSON field extraction... "
docker exec wazuh-manager tail -20 /var/ossec/logs/alerts/alerts.log | \
    grep "integration: suricata" -A 10 | \
    grep -q "alert.signature"
test_result $? "JSON fields properly extracted"

# Test 21: Alert metadata
echo -n "Test 21: Alert metadata completeness... "
docker exec wazuh-manager tail -20 /var/ossec/logs/alerts/alerts.log | \
    grep "integration: suricata" -A 10 | \
    grep -qE "src_ip|dest_ip|dest_port"
test_result $? "Alert contains network metadata"

echo ""
echo "=== PHASE 9: DASHBOARD READINESS ==="
echo ""

# Test 22: Alerts in JSON format
echo -n "Test 22: JSON alerts format... "
docker exec wazuh-manager test -f /var/ossec/logs/alerts/alerts.json
test_result $? "JSON alerts file exists"

# Test 23: Recent alerts available
echo -n "Test 23: Recent alerts in JSON... "
docker exec wazuh-manager tail -10 /var/ossec/logs/alerts/alerts.json 2>/dev/null | grep -q "rule"
test_result $? "Recent alerts available in JSON format"

echo ""
echo "=== PHASE 10: PERFORMANCE METRICS ==="
echo ""

# Calculate detection rate
if [ $NEW_SURICATA_ALERTS -gt 0 ]; then
    DETECTION_RATE=$((NEW_WAZUH_ALERTS * 100 / NEW_SURICATA_ALERTS))
else
    DETECTION_RATE=0
fi

echo "Performance Summary:"
echo "  - Suricata Detection: $NEW_SURICATA_ALERTS alerts"
echo "  - Wazuh Processing: $NEW_WAZUH_ALERTS alerts"
echo "  - Processing Rate: ${DETECTION_RATE}%"
echo "  - Rules Triggered: $RULES_TRIGGERED unique rules"

# Test 24: Processing rate
echo -n "Test 24: Alert processing rate... "
test $DETECTION_RATE -gt 0
test_result $? "Wazuh is processing Suricata alerts (${DETECTION_RATE}%)"

echo ""
echo "=================================="
echo "TEST SUMMARY"
echo "=================================="
echo ""
echo -e "Total Tests: ${BLUE}$TOTAL_TESTS${NC}"
echo -e "Passed: ${GREEN}$PASSED_TESTS${NC}"
echo -e "Failed: ${RED}$FAILED_TESTS${NC}"
echo ""

if [ $FAILED_TESTS -eq 0 ]; then
    echo -e "${GREEN}✓ ALL TESTS PASSED - Integration is fully functional!${NC}"
    RESULT=0
elif [ $PASSED_TESTS -gt $((TOTAL_TESTS / 2)) ]; then
    echo -e "${YELLOW}⚠ PARTIAL SUCCESS - Some features need attention${NC}"
    RESULT=1
else
    echo -e "${RED}✗ INTEGRATION ISSUES - Multiple failures detected${NC}"
    RESULT=2
fi

echo ""
echo "Detailed logs available at:"
echo "  - Wazuh alerts: docker exec wazuh-manager tail /var/ossec/logs/alerts/alerts.log"
echo "  - Suricata events: docker exec wazuh-manager tail /var/log/suricata/eve.json"
echo ""

exit $RESULT

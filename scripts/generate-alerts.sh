#!/bin/bash
#
# Generate Detectable Security Events
# Creates events that will definitely show up in Wazuh dashboard
#

echo "=========================================="
echo " Generating Detectable Security Events"
echo "=========================================="
echo ""

# Test 1: Generate failed SSH login attempts (will trigger brute force detection)
echo "[1] Generating Failed SSH Login Attempts..."
echo "    This should trigger 'Multiple authentication failures' alerts"

for i in {1..10}; do
    docker exec agent-file-server bash -c "logger -p auth.warning -t sshd 'Failed password for invalid user hacker$i from 192.168.2.100 port $((20000+i)) ssh2'"
    sleep 0.5
done

echo "    ✓ Generated 10 failed SSH attempts"
sleep 2

# Test 2: Generate sudo usage (privilege escalation monitoring)
echo ""
echo "[2] Generating Sudo Usage Events..."
echo "    This should trigger privilege escalation monitoring"

docker exec agent-web-server bash -c "logger -p authpriv.notice -t sudo 'testuser : TTY=pts/0 ; PWD=/home/testuser ; USER=root ; COMMAND=/bin/cat /etc/shadow'"
docker exec agent-db-server bash -c "logger -p authpriv.notice -t sudo 'dbuser : TTY=pts/0 ; PWD=/var/lib/mysql ; USER=root ; COMMAND=/bin/chmod 777 /etc/passwd'"

echo "    ✓ Generated suspicious sudo events"
sleep 2

# Test 3: Create and modify files in monitored directories
echo ""
echo "[3] Generating File Integrity Monitoring Events..."
echo "    This should trigger FIM alerts"

docker exec agent-web-server bash -c "echo 'unauthorized modification' > /etc/malicious-config-$(date +%s).conf && sleep 1 && rm -f /etc/malicious-config-*.conf"
docker exec agent-db-server bash -c "touch /usr/bin/suspicious-binary-$(date +%s) && sleep 1 && rm -f /usr/bin/suspicious-binary-*"
docker exec agent-file-server bash -c "echo 'backdoor' > /usr/sbin/rootkit-$(date +%s) && sleep 1 && rm -f /usr/sbin/rootkit-*"

echo "    ✓ Generated file modification events"
sleep 3

# Test 4: Generate authentication successes and failures
echo ""
echo "[4] Generating Authentication Events..."

docker exec agent-web-server bash -c "logger -p auth.info -t sshd 'Accepted password for root from 192.168.2.100 port 22222 ssh2'"
docker exec agent-web-server bash -c "logger -p auth.warning -t sshd 'Failed password for root from 192.168.2.100 port 22223 ssh2'"
docker exec agent-web-server bash -c "logger -p auth.warning -t sshd 'Failed password for admin from 192.168.2.100 port 22224 ssh2'"

echo "    ✓ Generated authentication events"
sleep 2

# Test 5: Generate suspicious process execution
echo ""
echo "[5] Generating Suspicious Process Events..."

docker exec agent-web-server bash -c "logger -p user.warning 'Possible rootkit: /tmp/.hidden/backdoor executed'"
docker exec agent-db-server bash -c "logger -p user.alert 'Critical: Unauthorized access to database files detected'"
docker exec agent-file-server bash -c "logger -p security.crit 'Security violation: Attempt to access /etc/shadow'"

echo "    ✓ Generated suspicious process events"
sleep 2

# Test 6: Generate web server attack patterns
echo ""
echo "[6] Generating Web Attack Patterns..."

# SQL Injection in Apache logs
docker exec agent-web-server bash -c "echo '192.168.2.100 - - [$(date +\"%d/%b/%Y:%H:%M:%S %z\")] \"GET /admin.php?id=1%20OR%201=1-- HTTP/1.1\" 200 1234 \"-\" \"sqlmap/1.0\"' >> /var/log/apache2/access.log"

# XSS attempt
docker exec agent-web-server bash -c "echo '192.168.2.100 - - [$(date +\"%d/%b/%Y:%H:%M:%S %z\")] \"GET /search.php?q=<script>alert(1)</script> HTTP/1.1\" 200 567 \"-\" \"Mozilla/5.0\"' >> /var/log/apache2/access.log"

# Directory traversal
docker exec agent-web-server bash -c "echo '192.168.2.100 - - [$(date +\"%d/%b/%Y:%H:%M:%S %z\")] \"GET /../../../../etc/passwd HTTP/1.1\" 404 289 \"-\" \"Nikto/2.1.5\"' >> /var/log/apache2/access.log"

# Shell shock
docker exec agent-web-server bash -c "echo '192.168.2.100 - - [$(date +\"%d/%b/%Y:%H:%M:%S %z\")] \"GET / HTTP/1.1\" 200 1234 \"-\" \"() { :; }; /bin/bash -c whoami\"' >> /var/log/apache2/access.log"

echo "    ✓ Generated web attack signatures"
sleep 2

# Test 7: Generate system security events
echo ""
echo "[7] Generating System Security Events..."

docker exec agent-web-server bash -c "logger -p kern.alert 'Firewall: Blocked connection from 192.168.2.100:54321'"
docker exec agent-db-server bash -c "logger -p daemon.crit 'Service mysql stopped unexpectedly - possible DoS attack'"
docker exec agent-file-server bash -c "logger -p auth.alert 'PAM: Authentication failure for illegal user from 192.168.2.100'"

echo "    ✓ Generated system security alerts"
sleep 2

# Test 8: Generate multiple rapid events (possible attack pattern)
echo ""
echo "[8] Generating Rapid Event Sequence (Attack Pattern)..."

for i in {1..5}; do
    docker exec agent-web-server bash -c "logger -p auth.warning 'Failed password for user$i from 192.168.2.100'"
    docker exec agent-web-server bash -c "echo '192.168.2.100 - - [$(date +\"%d/%b/%Y:%H:%M:%S %z\")] \"POST /admin/login.php HTTP/1.1\" 401 156 \"-\" \"BruteForce/1.0\"' >> /var/log/apache2/access.log"
done

echo "    ✓ Generated attack pattern sequence"
sleep 3

# Test 9: Restart Wazuh agents to ensure logs are sent
echo ""
echo "[9] Restarting Wazuh Agents to Flush Logs..."

for agent in agent-web-server agent-db-server agent-file-server; do
    docker exec $agent /var/ossec/bin/wazuh-control restart > /dev/null 2>&1
    echo "    ✓ Restarted agent: $agent"
done

sleep 5

echo ""
echo "=========================================="
echo " Event Generation Complete!"
echo "=========================================="
echo ""
echo "Generated Events:"
echo "  ✓ 10 Failed SSH login attempts"
echo "  ✓ Privilege escalation attempts (sudo)"
echo "  ✓ File integrity violations (FIM)"
echo "  ✓ Authentication events"
echo "  ✓ Suspicious process execution"
echo "  ✓ Web attacks (SQL injection, XSS, etc.)"
echo "  ✓ System security alerts"
echo "  ✓ Brute force patterns"
echo ""
echo "Wait 30-60 seconds for events to appear in dashboard"
echo ""
echo "Access Wazuh Dashboard:"
echo "  URL: https://localhost:443"
echo "  User: admin / admin"
echo ""
echo "Navigate to:"
echo "  1. Security events → Events"
echo "  2. Threat Hunting → Events"
echo "  3. Modules → Security Events"
echo ""
echo "Or check from command line:"
echo "  docker exec wazuh-manager tail -100 /var/ossec/logs/alerts/alerts.log"
echo ""

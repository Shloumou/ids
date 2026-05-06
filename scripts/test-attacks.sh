#!/bin/bash

VICTIM_IP="192.168.2.10"

echo "=========================================="
echo "IDS Testing - Attack Simulation"
echo "=========================================="
echo ""
echo "Target: $VICTIM_IP (Metasploitable)"
echo ""

# Test 1: ICMP Ping
echo "[Test 1] ICMP Ping Detection..."
docker exec attacker-kali ping -c 5 $VICTIM_IP
sleep 5

# Test 2: Port Scan
echo ""
echo "[Test 2] Port Scan Detection (Nmap SYN Scan)..."
docker exec attacker-kali nmap -sS -p 1-1000 $VICTIM_IP
sleep 5

# Test 3: Service Detection
echo ""
echo "[Test 3] Service Detection (Nmap -sV)..."
docker exec attacker-kali nmap -sV -p 21,22,80,139,445 $VICTIM_IP
sleep 5

# Test 4: Stealth Scans
echo ""
echo "[Test 4] Stealth Scans (NULL, FIN, XMAS)..."
docker exec attacker-kali nmap -sN $VICTIM_IP
docker exec attacker-kali nmap -sF $VICTIM_IP
docker exec attacker-kali nmap -sX $VICTIM_IP
sleep 5

# Test 5: Web Vulnerability Scan
echo ""
echo "[Test 5] Web Vulnerability Scan (Nikto)..."
docker exec attacker-kali nikto -h http://$VICTIM_IP -Tuning 1 -Display 1
sleep 5

# Test 6: SQL Injection Test
echo ""
echo "[Test 6] SQL Injection Detection..."
docker exec attacker-kali curl "http://$VICTIM_IP/mutillidae/index.php?page=user-info.php&username=admin'%20OR%20'1'='1&password=pass&user-info-php-submit-button=View+Account+Details"
sleep 5

# Test 7: SSH Brute Force Simulation
echo ""
echo "[Test 7] SSH Brute Force Attempt..."
for i in {1..5}; do
    docker exec attacker-kali timeout 2 ssh -o StrictHostKeyChecking=no -o ConnectTimeout=1 admin@$VICTIM_IP 2>/dev/null || true
    sleep 1
done

# Test 8: FTP Connection Attempt
echo ""
echo "[Test 8] FTP Connection Attempt..."
docker exec attacker-kali timeout 5 ftp -n $VICTIM_IP << EOF
user anonymous
pass anonymous
quit
EOF

echo ""
echo "=========================================="
echo "Attack simulation completed!"
echo ""
echo "Check alerts with:"
echo "  ./scripts/check-alerts.sh"
echo "=========================================="

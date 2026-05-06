#!/bin/bash

echo "=========================================="
echo "Installing Kali Attack Tools"
echo "=========================================="

docker exec -it attacker-kali bash -c "
    echo '[+] Updating package lists...'
    apt update -qq
    
    echo '[+] Installing essential tools...'
    apt install -y nmap metasploit-framework netcat-traditional hping3 nikto sqlmap hydra john dirb wfuzz curl wget net-tools iputils-ping dnsutils
    
    echo ''
    echo '[+] Verifying installations...'
    echo '  - Nmap: ' \$(nmap --version | head -n 1)
    echo '  - Metasploit: ' \$(msfconsole --version)
    echo '  - Nikto: ' \$(nikto -Version 2>&1 | head -n 1)
    echo '  - SQLMap: ' \$(sqlmap --version 2>&1 | head -n 1)
    echo '  - Hydra: ' \$(hydra -h | head -n 1)
    
    echo ''
    echo '[✓] All tools installed successfully!'
"

echo ""
echo "=========================================="
echo "Tools are ready for attack simulation!"
echo "=========================================="

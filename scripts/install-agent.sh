#!/bin/bash
#
# Wazuh Agent Installation and Registration Script
# This script installs and registers Wazuh agents on Ubuntu containers
#

set -e

WAZUH_MANAGER="${WAZUH_MANAGER:-wazuh-manager}"
WAZUH_MANAGER_IP="wazuh-manager"  # Use hostname for Docker DNS resolution
WAZUH_PROTOCOL="tcp"
WAZUH_REGISTRATION_PORT="1515"
WAZUH_AGENT_PORT="1514"

echo "========================================="
echo "Wazuh Agent Installation Script"
echo "========================================="
echo "Manager: $WAZUH_MANAGER"
echo "Manager IP: $WAZUH_MANAGER_IP"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root"
    exit 1
fi

# Get the hostname
AGENT_NAME=$(hostname)
echo "Installing Wazuh agent for: $AGENT_NAME"

# Update package lists
echo "[+] Updating package lists..."
apt-get update -qq

# Install required packages
echo "[+] Installing required packages..."
apt-get install -y curl apt-transport-https lsb-release gnupg2 > /dev/null 2>&1

# Add Wazuh repository
echo "[+] Adding Wazuh repository..."
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --no-tty --batch --dearmor -o /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | tee /etc/apt/sources.list.d/wazuh.list

# Update package lists again
apt-get update -qq

# Install Wazuh agent
echo "[+] Installing Wazuh agent..."
WAZUH_MANAGER="$WAZUH_MANAGER_IP" WAZUH_AGENT_NAME="$AGENT_NAME" apt-get install -y wazuh-agent=4.7.0-1 > /dev/null 2>&1

# Configure the agent
echo "[+] Configuring Wazuh agent..."
cat > /var/ossec/etc/ossec.conf <<EOF
<ossec_config>
  <client>
    <server>
      <address>$WAZUH_MANAGER_IP</address>
      <port>$WAZUH_AGENT_PORT</port>
      <protocol>$WAZUH_PROTOCOL</protocol>
    </server>
    <config-profile>ubuntu, ubuntu22, ubuntu22.04</config-profile>
    <notify_time>10</notify_time>
    <time-reconnect>60</time-reconnect>
    <auto_restart>yes</auto_restart>
    <crypto_method>aes</crypto_method>
  </client>

  <client_buffer>
    <disabled>no</disabled>
    <queue_size>5000</queue_size>
    <events_per_second>500</events_per_second>
  </client_buffer>

  <!-- Log analysis -->
  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/syslog</location>
  </localfile>

  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/auth.log</location>
  </localfile>

  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/kern.log</location>
  </localfile>

  <localfile>
    <log_format>apache</log_format>
    <location>/var/log/apache2/access.log</location>
  </localfile>

  <localfile>
    <log_format>apache</log_format>
    <location>/var/log/apache2/error.log</location>
  </localfile>

  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/mysql/error.log</location>
  </localfile>

  <!-- File integrity monitoring -->
  <syscheck>
    <disabled>no</disabled>
    <frequency>43200</frequency>
    <scan_on_start>yes</scan_on_start>
    
    <directories>/etc,/usr/bin,/usr/sbin</directories>
    <directories>/var/www</directories>
    <directories>/home</directories>

    <ignore>/etc/mtab</ignore>
    <ignore>/etc/hosts.deny</ignore>
    <ignore>/etc/mail/statistics</ignore>
    <ignore>/etc/random-seed</ignore>
    <ignore>/etc/random.seed</ignore>
    <ignore>/etc/adjtime</ignore>

    <nodiff>/etc/ssl/private.key</nodiff>

    <skip_nfs>yes</skip_nfs>
    <skip_dev>yes</skip_dev>
    <skip_proc>yes</skip_proc>
    <skip_sys>yes</skip_sys>
  </syscheck>

  <!-- Rootcheck -->
  <rootcheck>
    <disabled>no</disabled>
    <check_files>yes</check_files>
    <check_trojans>yes</check_trojans>
    <check_dev>yes</check_dev>
    <check_sys>yes</check_sys>
    <check_pids>yes</check_pids>
    <check_ports>yes</check_ports>
    <check_if>yes</check_if>
    <frequency>36000</frequency>
  </rootcheck>

  <!-- System inventory -->
  <wodle name="syscollector">
    <disabled>no</disabled>
    <interval>1h</interval>
    <scan_on_start>yes</scan_on_start>
    <hardware>yes</hardware>
    <os>yes</os>
    <network>yes</network>
    <packages>yes</packages>
    <ports all="no">yes</ports>
    <processes>yes</processes>
  </wodle>

  <!-- Security Configuration Assessment -->
  <sca>
    <enabled>yes</enabled>
    <scan_on_start>yes</scan_on_start>
    <interval>12h</interval>
    <skip_nfs>yes</skip_nfs>
  </sca>

  <!-- Active response -->
  <active-response>
    <disabled>no</disabled>
  </active-response>

  <labels>
    <label key="type">agent</label>
    <label key="hostname">$AGENT_NAME</label>
  </labels>

</ossec_config>
EOF

# Register the agent with the manager
echo "[+] Registering agent with Wazuh manager..."
/var/ossec/bin/agent-auth -m "$WAZUH_MANAGER_IP" -P "$WAZUH_REGISTRATION_PORT" -A "$AGENT_NAME"

# Enable and start Wazuh agent
echo "[+] Starting Wazuh agent..."
systemctl daemon-reload
systemctl enable wazuh-agent
systemctl start wazuh-agent

# Check agent status
sleep 3
if systemctl is-active --quiet wazuh-agent; then
    echo ""
    echo "========================================="
    echo "✓ Wazuh agent installed successfully!"
    echo "  Agent Name: $AGENT_NAME"
    echo "  Manager: $WAZUH_MANAGER_IP"
    echo "  Status: Running"
    echo "========================================="
    
    # Show agent status
    echo ""
    echo "Agent Status:"
    /var/ossec/bin/wazuh-control status
    
    # Show agent info
    echo ""
    echo "Agent Info:"
    /var/ossec/bin/agent-auth -i
else
    echo ""
    echo "========================================="
    echo "✗ Failed to start Wazuh agent"
    echo "========================================="
    systemctl status wazuh-agent
    exit 1
fi

echo ""
echo "Installation complete!"

#!/bin/bash

# Find the Docker bridge network interface
echo "==========================================="
echo "Starting Suricata NIDS"
echo "==========================================="

# List all available interfaces
echo "Available interfaces:"
ip link show | grep -E '^[0-9]+:' | awk -F': ' '{print "  - " $2}'

# Use NETWORK_INTERFACE env var if set, otherwise try to find bridge
if [ -n "$NETWORK_INTERFACE" ]; then
    INTERFACE="$NETWORK_INTERFACE"
    echo "Using configured interface: $INTERFACE"
    if ! ip link show "$INTERFACE" > /dev/null 2>&1; then
        echo "WARNING: Configured interface '$INTERFACE' not found. Falling back to auto-detect."
        INTERFACE=""
    fi
fi

if [ -z "$INTERFACE" ]; then
    # Prefer bridge that owns the IDS subnet gateway (192.168.2.1)
    BRIDGE_IFACE=$(ip -o -4 addr show | awk '/192\.168\.2\.1\// {print $2; exit}')

    # If no interface matches the IDS subnet, try to find any Docker bridge
    if [ -z "$BRIDGE_IFACE" ]; then
        BRIDGE_IFACE=$(ip link show | grep -o 'br-[a-f0-9]\{12\}' | head -1)
    fi

    # If no bridge found, try ens33 (common physical interface)
    if [ -z "$BRIDGE_IFACE" ]; then
        if ip link show ens33 > /dev/null 2>&1; then
            BRIDGE_IFACE="ens33"
        else
            # Fallback to docker0
            BRIDGE_IFACE="docker0"
        fi
    fi
    INTERFACE="$BRIDGE_IFACE"
    echo "Auto-detected interface: $INTERFACE"
fi

# Create log directory
mkdir -p /var/log/suricata

# Verify interface exists and set to promiscuous mode
if ip link show "$INTERFACE" > /dev/null 2>&1; then
    echo "Interface $INTERFACE found - enabling promiscuous mode"
    ip link set "$INTERFACE" promisc on 2>/dev/null || echo "Note: Could not set promiscuous mode (may need privileged)"
    echo "Interface status:"
    ip link show "$INTERFACE" | grep -E '(UP|PROMISC)'
else
    echo "ERROR: Interface $INTERFACE not found!"
    exit 1
fi

# Start Suricata
echo "Starting Suricata on interface $INTERFACE..."
echo "==========================================="
exec suricata -c /etc/suricata/suricata.yaml -i "$INTERFACE" -v

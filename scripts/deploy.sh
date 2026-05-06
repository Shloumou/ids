#!/bin/bash

echo "=========================================="
echo "Hybrid IDS Platform Deployment"
echo "=========================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Stop and remove existing containers
echo "Cleaning up existing containers..."
docker-compose down -v 2>/dev/null

# Set permissions
echo "Setting permissions..."
chmod +x suricata/entrypoint.sh 2>/dev/null
chmod +x scripts/*.sh 2>/dev/null

# Pull images
echo "Pulling Docker images..."
docker-compose pull

# Build custom images
echo "Building custom images..."
docker-compose build

# Start services
echo "Starting services..."
docker-compose up -d

# Wait for services to be ready
echo "Waiting for services to initialize (90 seconds)..."
sleep 90

# Check service status
echo ""
echo "=========================================="
echo "Service Status:"
echo "=========================================="
docker-compose ps

# Display access information
echo ""
echo "=========================================="
echo "Access Information:"
echo "=========================================="
echo "Wazuh Dashboard: https://localhost:443"
echo "  Username: admin"
echo "  Password: SecretPassword"
echo ""
echo "Wazuh API: https://localhost:55000"
echo "  Username: wazuh-wui"
echo "  Password: MyS3cr37P450r.*-"
echo ""
echo "Metasploitable (Victim): 192.168.2.10"
echo "Kali Linux (Attacker): 192.168.2.100"
echo ""
echo "=========================================="
echo "To access Kali container:"
echo "  docker exec -it attacker-kali /bin/bash"
echo ""
echo "To view Suricata logs:"
echo "  docker exec -it suricata-nids tail -f /var/log/suricata/eve.json"
echo ""
echo "To view Wazuh logs:"
echo "  docker exec -it wazuh-manager tail -f /var/ossec/logs/alerts/alerts.log"
echo "=========================================="

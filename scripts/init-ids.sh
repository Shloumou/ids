#!/bin/bash

# Initialize the Hybrid IDS platform

# Start the Docker containers
docker-compose up -d

# Wait for services to be ready
echo "Waiting for services to start..."
sleep 30

# Initialize Suricata rules
echo "Initializing Suricata rules..."
docker exec -it hybrid-ids-platform_suricata_1 suricata-update

# Start Wazuh manager
echo "Starting Wazuh manager..."
docker exec -it hybrid-ids-platform_wazuh-manager_1 /var/ossec/bin/ossec-control start

# Display status
echo "Hybrid IDS platform initialized successfully."
#!/bin/bash

# Update Suricata rules
suricata-update

# Restart Suricata to apply new rules
docker-compose restart suricata

# Update Wazuh rules
curl -X GET "http://wazuh-manager:55000/rules" -H "Authorization: Bearer <YOUR_WAZUH_API_TOKEN>"

# Restart Wazuh Manager to apply new rules
docker-compose restart wazuh-manager

echo "Suricata and Wazuh rules updated successfully."
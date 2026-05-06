# Hybrid Intrusion Detection System (IDS) Platform

This project implements a Hybrid Intrusion Detection System (IDS) platform that integrates Suricata as a Network Intrusion Detection System (NIDS) and Wazuh as a Host Intrusion Detection System (HIDS). The architecture is designed to provide comprehensive monitoring and alerting capabilities for network and host activities.

## Project Structure

The project consists of the following components:

- **docker-compose.yml**: Defines the services for the Hybrid IDS platform, including Suricata, Wazuh Manager, Wazuh Indexer, Wazuh Dashboard, Elasticsearch, and Logstash.
- **Suricata**: A network intrusion detection system that monitors network traffic.
  - **Dockerfile**: Instructions to build the Suricata container.
  - **suricata.yaml**: Main configuration file for Suricata.
  - **rules/local.rules**: Custom rules for detecting specific network traffic patterns.
  - **logs/**: Directory for storing Suricata logs.
  
- **Wazuh**: A host intrusion detection system that monitors host activities.
  - **wazuh-manager/**: Contains the Wazuh Manager service.
    - **Dockerfile**: Instructions to build the Wazuh Manager container.
    - **ossec.conf**: Main configuration file for Wazuh.
  - **wazuh-indexer/**: Responsible for storing and indexing alerts.
    - **opensearch.yml**: Configuration for the Wazuh Indexer.
  - **wazuh-dashboard/**: Provides a web interface for visualizing alerts.
    - **opensearch_dashboards.yml**: Configuration for the Wazuh Dashboard.
  
- **Elasticsearch**: Used for storing and searching logs and alerts.
  - **elasticsearch.yml**: Configuration for the Elasticsearch service.
  
- **Logstash**: Processes logs and sends them to Elasticsearch.
  - **Dockerfile**: Instructions to build the Logstash container.
  - **logstash.conf**: Pipeline configuration for processing incoming logs.
  - **pipelines.yml**: Specifies the pipelines that Logstash will use.
  
- **Scripts**: Contains utility scripts for managing the IDS environment.
  - **init-ids.sh**: Initializes the IDS environment.
  - **update-rules.sh**: Updates Suricata and Wazuh rules.
  
- **Configs**: Configuration files for additional services.
  - **filebeat.yml**: Configures Filebeat to ship logs from Suricata to Wazuh Manager.

## Setup Instructions

1. **Clone the repository**:
   ```
   git clone <repository-url>
   cd hybrid-ids-platform
   ```

2. **Build and start the services**:
   ```
   docker-compose up -d
   ```

3. **Access the Wazuh Dashboard**:
   Open your web browser and navigate to `http://localhost:5601`.

4. **Monitor logs**:
   Suricata logs will be available in the `suricata/logs` directory, and Wazuh alerts can be viewed in the Wazuh Dashboard.

## Usage Guidelines

- Customize Suricata rules in `suricata/rules/local.rules` to detect specific network threats.
- Modify Wazuh's `ossec.conf` to adjust monitoring settings and alert rules.
- Use the provided scripts to initialize the environment and update rules as needed.

## Contributing

Contributions are welcome! Please submit a pull request or open an issue for any enhancements or bug fixes.
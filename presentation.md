# Hybrid Intrusion Detection System
## Integrated Security Platform Presentation
**Date:** January 19, 2026
**Team:** Security Research Team

---

# Slide 1: Title Slide
# Hybrid Intrusion Detection System (IDS) Platform
## Integrating Suricata NIDS & Wazuh SIEM
**Presented by:** Security Research Team
**Project Repository:** https://github.com/your-repo/hybrid-ids-platform

---

# Slide 2: Project Overview

## What is this Project?
We built a unified security platform that combines **Network Detection** (watching traffic) with **Host Security** (watching system logs) into one system.

## The Challenge
*   **Disconnected Tools:** Network tools and System tools rarely communicate, creating blind spots.
*   **Missing Context:** It's hard to know if a network attack actually succeeded without checking the server logs manually.
*   **Complexity:** Setting up enterprise monitoring usually requires expensive hardware and difficult configuration.

## Our Solution
*   **Full Integration:** Suricata detects the attack on the wire; Wazuh confirms if it hit the server.
*   **Centralized Dashboard:** All alerts appear in one single web interface.
*   **Easy Deployment:** The entire system runs in Docker containers, installable in minutes.

---

# Slide 3: Core Technologies

## 1. Suricata (NIDS)
*   **Role:** The "Eyes" on the network.
*   **Function:** Deep Packet Inspection (DPI), signature matching, protocol analysis.
*   **Output:** EVE JSON format for machine parsing.

## 2. Wazuh (SIEM)
*   **Role:** The "Brain" of the operation.
*   **Function:** Log aggregation, rules engine, correlation, alerts.
*   **Components:** Manager (Analysis), Indexer (Storage), Dashboard (UI).

## 3. Docker & Compose
*   **Role:** The Infrastructure.
*   **Function:** Managed microservices architecture with isolated networking.

---

# Slide 4: System Architecture

## Architecture Diagram Overview
*(Visual representation of the Docker environment)*

1.  **Network Layer (`ids-network`)**: A dedicated bridge subnet (`192.168.2.0/24`) connecting all containers.
2.  **Traffic Mirroring**:
    *   **Attacker (Kali)** sends traffic to **Victim (Metasploitable)**.
    *   Traffic is transparently mirrored to **Suricata**.
3.  **Data Pipeline**:
    *   **Suricata** analyzes traffic $\rightarrow$ Writes to `eve.json` (Shared Volume).
    *   **Wazuh Manager** reads `eve.json` $\rightarrow$ Decodes & Correlates.
    *   **Wazuh Indexer** stores data.
    *   **Wazuh Dashboard** visualizes the alerts.

## Key Deployment Details
*   **Zero-Latency Handoff**: Using Docker shared volumes instead of network forwarding for logs eliminates lag.
*   **Scalability**: New agents can be added simply by pointing them to the Manager IP.

---

# Slide 5: Implementation - Detection Logic

## Threat Detection Process
We implemented specific rules to catch common OWASP Top 10 vulnerabilities.

### 1. SQL Injection (SQLi)
*   **Network Signature**: Looks for `UNION SELECT` or `OR 1=1` in HTTP URIs.
*   **Outcome**: Critical Alert (Level 10) - MITRE T1190.

### 2. Cross-Site Scripting (XSS)
*   **Network Signature**: Looks for `<script>` tags or `onerror=` events in payloads.
*   **Outcome**: High Alert (Level 10) - MITRE T1059.

### 3. Command Injection
*   **Network Signature**: Detection of system chaining characters (`;`, `|`) and binary references (`/bin/sh`).
*   **Outcome**: Critical Alert (Level 12).

---

# Slide 6: Results & Validation

## Simulation Metrics (Kali Linux)
We conducted a comprehensive test suite with 15 specific attack vectors.

| Attack Type | Detection Status | Latency |
| :--- | :--- | :--- |
| SQL Injection | ✅ Detected | < 1s |
| XSS Attack | ✅ Detected | < 1s |
| Port Scanning | ✅ Detected | ~5s (Threshold) |
| Directory Traversal | ✅ Detected | < 1s |
| **Total Success Rate** | **100% (15/15)** | **Success** |

## Dashboard Overview
*   **Total Events**: 628+ Security Events Indexed.
*   **Sources**: Correlated data from Syslog (Host) and Suricata (Network).

---

# Slide 7: Conclusion & Future Work

## Summary
We successfully deployed a production-ready Hybrid IDS. The system proves that open-source tools (Suricata + Wazuh) can provide enterprise-grade security visibility when properly integrated.

## Key Achievements
1.  Full containerization.
2.  100% processing rate of network alerts.
3.  Unified reporting meeting PCI-DSS standards.

## Future Roadmap
*   **IPS Mode**: Enabling blocking (Suricata IPS) via fail2ban or firewall integration.
*   **Clustering**: Deploying Wazuh in a multi-node cluster for high availability.
*   **Email Alerts**: Configuring SMTP for real-time email notifications.

---
# Slide 8: Q&A
**Thank You!**

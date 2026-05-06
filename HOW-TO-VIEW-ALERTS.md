# How to View Alerts in Wazuh Dashboard

## ✅ Good News: Alerts ARE Being Detected!

Your system is currently detecting:
- **Host-based anomaly detection** (Rootcheck - detecting potential trojans)
- **Agent lifecycle events** (start/stop)
- **Security Configuration Assessment** (CIS compliance checks)
- **File integrity monitoring** events

## Step-by-Step Guide to View Alerts

### Step 1: Access the Dashboard
1. Open your browser
2. Go to: **https://localhost:443**
3. Accept the security warning (self-signed certificate)
4. Login with:
   - **Username:** `admin`
   - **Password:** `admin`

### Step 2: Navigate to Security Events

**Option A - Security Events Page:**
1. Click on the "hamburger menu" (☰) in the top-left
2. Click **"Security events"** 
3. You'll see a dashboard with:
   - Event count over time
   - Top agents
   - Rule distribution
   - Alert level breakdown

**Option B - Threat Hunting:**
1. Click the hamburger menu (☰)
2. Navigate to **"Threat Hunting"** → **"Events"**
3. Here you can see all events in a table format

**Option C - Modules View:**
1. Go to **"Modules"** in the left sidebar
2. Select an agent from the dropdown (top-left)
3. Click **"Security events"**

### Step 3: What You Should See Right Now

Current alerts in your system:
```
✓ Host-based anomaly detection (Level 7)
  - Rootcheck scanning for potential compromises
  
✓ Agent start/stop events (Level 3)  
  - Your agents connecting/reconnecting
  
✓ CIS Benchmark compliance checks (Level 7)
  - Security configuration assessments
```

### Step 4: Filter and Search

In the Events view, you can:
- **Filter by time range** (top-right calendar icon)
- **Filter by agent** (dropdown menu)
- **Filter by rule level** (severity)
- **Search for specific terms** (search bar)

### Step 5: View Alert Details

1. Click on any alert in the list
2. You'll see detailed information:
   - Agent name
   - Rule ID and description
   - Timestamp
   - Full alert data (JSON)
   - MITRE ATT&CK mapping (if applicable)

## Expected Alerts by Type

### Currently Active Alerts:

**1. Rootcheck Alerts (Rule 510 - Level 7)**
```
Description: Host-based anomaly detection event
Details: Scanning for trojaned files, rootkits, and system anomalies
```

**2. Agent Lifecycle (Rules 503, 506 - Level 3)**
```
Description: Agent started/stopped
Details: Normal agent connectivity events
```

**3. SCA Compliance (Rule 19004 - Level 7)**
```
Description: CIS Ubuntu benchmark results
Details: System scored 38% on security compliance
```

## Generating More Attack Alerts

To see **attack-related** alerts, run:
```bash
./scripts/generate-alerts.sh
```

This will generate:
- Failed SSH login attempts
- Privilege escalation attempts
- File integrity violations
- Web attack patterns
- System security events

**Wait 30-60 seconds** after running, then refresh the dashboard.

## Troubleshooting

### If you don't see any alerts:

1. **Check time range**: Make sure the time range selector (calendar icon) is set to "Last 24 hours" or "Last 7 days"

2. **Verify agents are active**:
   ```bash
   docker exec wazuh-manager /var/ossec/bin/agent_control -lc
   ```

3. **Check alert log**:
   ```bash
   docker exec wazuh-manager tail -50 /var/ossec/logs/alerts/alerts.log
   ```

4. **Restart Wazuh manager** (if needed):
   ```bash
   docker-compose restart wazuh-manager
   ```

5. **Clear browser cache** and reload the dashboard

### If dashboard is slow or not loading:

1. Wait 2-3 minutes for indexer to process events
2. Check dashboard logs:
   ```bash
   docker-compose logs wazuh-dashboard | tail -50
   ```

3. Restart the dashboard:
   ```bash
   docker-compose restart wazuh-dashboard
   ```

## Useful Dashboard Sections

### For Security Monitoring:
- **Security events** → Real-time alerts
- **Threat Hunting** → Search and investigate
- **MITRE ATT&CK** → Attack technique mapping

### For Compliance:
- **Security Configuration Assessment** → CIS benchmarks
- **Regulatory Compliance** → PCI DSS, GDPR, etc.

### For Agent Management:
- **Agents** → View all agents and their status
- **Management** → Agent configuration

## Quick Command Reference

```bash
# View recent alerts
docker exec wazuh-manager tail -100 /var/ossec/logs/alerts/alerts.log | grep "Rule:"

# Check active agents
docker exec wazuh-manager /var/ossec/bin/agent_control -l

# Generate test alerts
./scripts/generate-alerts.sh

# Verify platform status
./scripts/verify-alerts.sh

# Full platform check
./scripts/quick-status.sh
```

## Summary

✅ **Your IDS platform IS working and detecting events!**

You currently have:
- 5 active agents
- Multiple alert types being generated
- 2MB of alert data
- Rootcheck, SCA, and agent monitoring active

The alerts are there - you just need to navigate to the correct section in the dashboard to see them! 🎉

# How to View Suricata Alerts in Wazuh Dashboard

## Quick Access Guide

### Step 1: Login to Dashboard
- **URL:** https://localhost:443
- **Username:** admin
- **Password:** admin

### Step 2: Navigate to Discover
1. Click on the **☰ menu** (top left)
2. Select **"Discover"** or **"OpenSearch Dashboards" → "Discover"**

### Step 3: Search for Suricata Alerts

**Important:** The integration field is nested under `data`, so use:

#### ✅ CORRECT Search Queries:
```
data.integration:suricata
```
OR
```
data.@source:suricata
```
OR
```
rule.id:866*
```

#### ❌ WRONG (won't work):
```
integration:suricata    ← Missing "data." prefix
```

### Step 4: Apply Filters

**Method 1: Using Search Bar**
- In the search bar at the top, type: `data.integration:suricata`
- Press Enter

**Method 2: Using Add Filter**
1. Click **"+ Add filter"** button
2. Field: `data.integration`
3. Operator: `is`
4. Value: `suricata`
5. Click **"Save"**

**Method 3: Filter by Rule ID**
1. Click **"+ Add filter"**
2. Field: `rule.id`
3. Operator: `is one of`
4. Value: `86600, 86601, 86602, 86620, 86621`
5. Click **"Save"**

### Step 5: Verify Results

You should see **28 alerts** (as of last test) with:
- Rule IDs: 86600-86651
- Descriptions like:
  - "Suricata: Critical severity alert - SQL Injection"
  - "Suricata: Critical severity alert - SQLMap Scanner Detected"
  - "Suricata: Critical severity alert - Nikto Web Scanner Detected"

### Common Fields to Display

Add these columns for better visibility:

1. **rule.id** - The Suricata rule number (866xx)
2. **rule.description** - What attack was detected
3. **data.src_ip** - Attacker IP (192.168.2.100)
4. **data.dest_ip** - Target IP (192.168.2.10)
5. **data.alert.signature** - Suricata signature name
6. **data.alert.severity** - Attack severity (1=critical, 2=high)
7. **timestamp** - When the attack occurred

**To add columns:**
- Click the **+** icon next to any field name in the left sidebar
- The field will be added as a column in the results table

### Alternative Views

#### View by Attack Type
```
data.alert.signature:"SQL Injection"
```

#### View Critical Alerts Only
```
data.integration:suricata AND data.alert.severity:1
```

#### View Specific Source IP
```
data.integration:suricata AND data.src_ip:192.168.2.100
```

#### View Last Hour
```
data.integration:suricata
```
Then set time range to "Last 1 hour" in the top-right time picker

### Creating a Saved Search

1. After applying your filters, click **"Save"** (top right)
2. Name it: "Suricata Alerts"
3. Click **"Save"**
4. Now you can quickly access this view from **"Discover" → "Open"**

### Creating a Dashboard

1. Go to **Dashboard** from the menu
2. Click **"Create new dashboard"**
3. Click **"Add"** → **"Add from library"** or **"Create new"**
4. Add visualizations:
   - **Pie chart:** Attack types (data.alert.signature.keyword)
   - **Bar chart:** Alerts over time (timestamp)
   - **Data table:** Top source IPs (data.src_ip)
   - **Metric:** Total alert count
5. Save dashboard as "Suricata Security Overview"

### Troubleshooting

#### "No results found"
**Check:**
1. ✅ Are you using `data.integration:suricata` (with "data." prefix)?
2. ✅ Is the time range correct? (expand to "Last 24 hours" or "Last 7 days")
3. ✅ Are there any other filters applied? (clear them)

**Verify alerts exist:**
```bash
docker exec wazuh-manager grep -c "Rule: 866" /var/ossec/logs/alerts/alerts.log
```

#### "Field not found"
- The field might be `data.@source` instead of `data.integration`
- Try: `data.@source:suricata`

#### Refresh the index pattern
1. Go to **Stack Management** → **Index Patterns**
2. Select `wazuh-alerts-*`
3. Click **"Refresh field list"** (top right)
4. Return to Discover and try again

### Quick Test Query

Run this to confirm alerts are indexed:
```bash
curl -k -u admin:admin "https://localhost:9200/wazuh-alerts-*/_search?size=0&q=data.integration:suricata" 2>/dev/null | grep -o '"value":[0-9]*' | head -1
```

Should return: `"value":28` (or higher)

### Summary

**Working Search Queries:**
- ✅ `data.integration:suricata` → 28 results
- ✅ `data.@source:suricata` → 28 results  
- ✅ `rule.id:866*` → 28 results
- ✅ `rule.id:(86600 OR 86620 OR 86621)` → Filter by specific rules

**Field Structure:**
```json
{
  "rule": {
    "id": "86620",
    "description": "Suricata: Critical severity alert - SQL Injection"
  },
  "data": {
    "integration": "suricata",
    "@source": "suricata",
    "src_ip": "192.168.2.100",
    "dest_ip": "192.168.2.10",
    "alert": {
      "signature": "SQL Injection - OR 1=1",
      "severity": "1"
    }
  }
}
```

**Need Help?**
- Check [TEST-RESULTS.md](TEST-RESULTS.md) for test details
- Check [SURICATA-WAZUH-INTEGRATION.md](SURICATA-WAZUH-INTEGRATION.md) for configuration
- Run test: `./scripts/test-suricata-integration.sh`

---

**Last Updated:** January 15, 2026  
**Total Suricata Alerts:** 28+  
**Status:** ✅ Operational

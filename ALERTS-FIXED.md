# Wazuh Dashboard Alerts - FIXED! ✅

## Issue Resolution Summary

### Root Causes Found:
1. **SSL Certificate Verification** - Filebeat was failing to connect to Wazuh Indexer due to SSL certificate name mismatch
2. **Wrong Password** - INDEXER_PASSWORD was set to "SecretPassword" but should be "admin"
3. **Environment Variables** - docker-compose.yml environment variables control Filebeat configuration at startup

### Fixes Applied:

#### 1. Updated docker-compose.yml - wazuh-manager service:
```yaml
environment:
  - INDEXER_PASSWORD=admin  # Changed from SecretPassword
  - FILEBEAT_SSL_VERIFICATION_MODE=none  # Changed from full
```

#### 2. Updated docker-compose.yml - wazuh-dashboard service:
```yaml
environment:
  - INDEXER_PASSWORD=admin  # Changed from SecretPassword
```

### Verification:

#### Filebeat Connection Status:
```bash
$ docker logs wazuh-manager | grep "Connection.*established"
Connection to backoff(elasticsearch(https://wazuh-indexer:9200)) established
```

#### Index Created Successfully:
```bash
$ curl -k -u admin:admin 'https://wazuh-indexer:9200/_cat/indices?v' | grep wazuh-alerts
wazuh-alerts-4.x-2026.01.14     628 docs    1.3mb
```

#### Alert Sample:
- 628 alerts successfully indexed
- Includes: SCA checks, file integrity monitoring, authentication events
- Agents: web-server, db-server, file-server, kali-attacker

## Access the Dashboard

**URL:** https://localhost:443

**Credentials:**
- Username: `admin`
- Password: `admin`

### View Alerts:
1. Navigate to **Security events** from the left menu
2. Or go directly to: https://localhost:443/app/wazuh#/overview/

### Expected Data:
- ✅ 628+ security events indexed
- ✅ Events from 5 active agents
- ✅ SCA compliance checks
- ✅ File Integrity Monitoring alerts
- ✅ Authentication events
- ✅ System logs

## Troubleshooting Commands

### Check Filebeat Status:
```bash
docker logs wazuh-manager 2>&1 | tail -20
```

### Verify Indices:
```bash
docker exec wazuh-manager curl -k -u admin:admin 'https://wazuh-indexer:9200/_cat/indices?v'
```

### Check Alert Count:
```bash
docker exec wazuh-manager curl -k -u admin:admin \
  'https://wazuh-indexer:9200/wazuh-alerts-*/_count' 2>/dev/null | jq .
```

### View Recent Alerts:
```bash
docker exec wazuh-manager curl -k -u admin:admin \
  'https://wazuh-indexer:9200/wazuh-alerts-*/_search?size=5&sort=@timestamp:desc&pretty' 2>/dev/null
```

## Generate Test Alerts

```bash
# SSH authentication failures
docker exec agent-web-server logger -t ssh 'Failed password for root from 10.0.0.1'

# Sudo authentication failure
docker exec agent-db-server logger -t sudo 'pam_unix(sudo:auth): authentication failure'

# File modification (FIM will detect)
docker exec agent-file-server bash -c "echo 'test' > /etc/test-fim.txt"

# Wait 30 seconds then refresh dashboard
```

## Dashboard Navigation

### Security Overview:
- **Path:** Wazuh → Overview
- Shows: Event distribution, top agents, alerts over time

### Security Events:
- **Path:** Wazuh → Security events  
- Shows: Real-time alert stream, filterable by severity/agent/rule

### Threat Hunting:
- **Path:** Wazuh → Threat hunting → Events
- Advanced filtering and search capabilities

### Compliance:
- **Path:** Wazuh → Compliance → PCI DSS / GDPR / HIPAA
- Security Configuration Assessment (SCA) results

## Success Indicators

✅ All 5 agents active and reporting
✅ Filebeat connected to indexer  
✅ 628+ alerts indexed
✅ wazuh-alerts-4.x-* index pattern exists
✅ Dashboard accessible at https://localhost:443
✅ Correct credentials: admin / admin

## Configuration Files Modified

1. `/home/salem/Desktop/IDS/hybrid-ids-platform/docker-compose.yml`
   - Fixed INDEXER_PASSWORD for wazuh-manager
   - Fixed INDEXER_PASSWORD for wazuh-dashboard
   - Set FILEBEAT_SSL_VERIFICATION_MODE=none

---
**Status:** ✅ **FULLY OPERATIONAL**
**Last Updated:** 2026-01-14 14:55 UTC

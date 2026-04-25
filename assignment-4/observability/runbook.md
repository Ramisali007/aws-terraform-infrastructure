# Observability Runbook

## Overview
Prometheus scrapes Jenkins metrics via the **Prometheus Metrics Plugin** (installed on Jenkins).  
Grafana visualises those metrics on the Jenkins pipeline dashboard.

## Starting the Stack

```bash
cd assignment-4/observability
docker compose up -d
```

- Prometheus UI: http://localhost:9090
- Grafana UI:    http://localhost:3001  (admin / admin123)

## Jenkins Prometheus Plugin

1. Install **Prometheus metrics** plugin from Jenkins Plugin Manager.
2. Go to **Manage Jenkins → System → Prometheus** → enable endpoint.
3. Verify: `curl http://<JENKINS_IP>:8080/prometheus`

## Grafana Dashboard Import

1. Login to Grafana → **+** → Import
2. Upload `dashboard.json` from this folder
3. Select Prometheus data source → Import

## Key Metrics to Monitor

| Metric | Description |
|--------|-------------|
| `default_jenkins_builds_duration_milliseconds_summary` | Build duration |
| `default_jenkins_builds_failed_build_count` | Failed build count |
| `default_jenkins_builds_success_build_count` | Successful build count |
| `default_jenkins_queue_size_value` | Queue size |

## Alerts (Configure in Grafana)

- **Build failure rate > 20%** in last 1 hour → alert
- **Build queue > 5** jobs waiting → alert
- **Jenkins scrape down** → critical alert

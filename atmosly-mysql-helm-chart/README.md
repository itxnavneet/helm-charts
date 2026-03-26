# atmosly-mysql-helm-chart

Self-managed MySQL Helm chart for Atmosly datasources.

## Overview

| Property | Value |
|---|---|
| MySQL Version | 8.0.35 (official `docker.io/mysql`) |
| Architecture | Standalone (single primary, no replication) |
| HA | ❌ Disabled |
| Backup / Restore | ❌ Removed |
| Metrics | ✅ `prom/mysqld-exporter:v0.15.1` |
| ServiceMonitor | ✅ Prometheus Operator |
| NetworkPolicy | ✅ Optional (disabled by default) |
| RBAC | ✅ Optional (disabled by default) |
| Storage Class | `standard` |
| PVC Size | `8Gi` (configurable) |

## Image change from previous chart

| Component | Old (bitnamilegacy) | New (official) |
|---|---|---|
| MySQL | `bitnamilegacy/mysql:8.0.35-debian-11-r0` | `mysql:8.0.35` |
| Exporter | `bitnamilegacy/mysqld-exporter:0.15.0-debian-11-r71` | `prom/mysqld-exporter:v0.15.1` |
| Slow-log | `busybox:1.28` | `busybox:1.36` |
| Bitnami common | dependency | ❌ removed — fully self-contained |

## Data paths (official MySQL image)

| Path | Purpose |
|---|---|
| `/var/lib/mysql` | Data directory (PVC mount) |
| `/etc/mysql/conf.d/my.cnf` | Custom MySQL config (ConfigMap) |
| `/docker-entrypoint-initdb.d/` | Init SQL scripts (ConfigMap) |
| `/var/lib/mysql/slow-log.log` | Slow query log (tailed by busybox sidecar) |

## Install

```bash
helm install mysql . \
  --namespace datasources \
  --create-namespace \
  -f values.yaml
```

## Upgrade

```bash
helm upgrade mysql . --namespace datasources -f values.yaml
```

## Key values

```yaml
auth:
  rootPassword: "root"
  database: "test_db"
  username: "user"
  password: "password"

primary:
  persistence:
    storageClass: "standard"
    size: "8Gi"
  resources:
    limits:
      cpu: 350m
      memory: 1Gi
    requests:
      cpu: 200m
      memory: 700Mi

metrics:
  enabled: true
  serviceMonitor:
    enabled: true
    labels:
      release: prometheus-operator
```

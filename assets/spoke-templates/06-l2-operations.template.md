# L2 Operations — [SERVICE NAME]

> **Spoke Level — Section 06 (L2 Operations)**
> **Divio Category:** How-To Guide
> **Primary Audience:** L2 Operations

Last reviewed: YYYY-MM-DD

---

## 1. Release & CI/CD Guides

### Pipeline Overview

| Pipeline | Trigger | Duration | Purpose |
|----------|---------|----------|---------|
| CI (PR) | Pull request opened | ~5 min | Run tests + quality gates |
| Deploy to Staging | Merge to `main` | ~3 min | Auto-deploy to staging |
| Deploy to Production | Manual approval | ~5 min | Deploy to production after approval |
| Hotfix | Manual trigger from `hotfix/*` branch | ~5 min | Emergency bypass (see below) |

### Manual Deployment Steps

```bash
# 1. Verify the latest build passed on main
gh run list --branch main --limit 1

# 2. Trigger the production deployment workflow
gh workflow run deploy-production.yml --ref main

# 3. Monitor the deployment
gh run watch

# 4. Verify the deployment
curl https://api.example.com/[service]/health
# Expected: {"status": "healthy"}
```

### Emergency Bypass Procedure

> Use ONLY for critical production fixes. Requires L2 lead approval.

```bash
# 1. Create a hotfix branch from the production tag
git checkout -b hotfix/critical-fix v1.2.0

# 2. Apply the fix and commit
git add .
git commit -m "fix: critical production issue"

# 3. Push and trigger the hotfix pipeline
git push origin hotfix/critical-fix
gh workflow run hotfix-deploy.yml --ref hotfix/critical-fix

# 4. MANDATORY: Create a backport PR to main within 24 hours
git checkout main
git cherry-pick hotfix/critical-fix
git push origin main
```

### Rollback Procedure

```bash
# 1. Identify the previous stable version
git tag --sort=-creatordate | head -5

# 2. Trigger rollback deployment
gh workflow run rollback.yml -f version=v1.1.0

# 3. Verify rollback
curl https://api.example.com/[service]/health
curl https://api.example.com/[service]/version
# Expected: {"version": "1.1.0"}
```

---

## 2. Database & Schemas

### Migration Procedures

#### Applying a Migration

**Operational window:** [e.g., Sundays 02:00-04:00 UTC, low-traffic window]

```bash
# 1. Connect to the target database
ssh bastion.[environment]
psql -h [db-host] -U [user] -d [database]

# 2. Create a pre-migration backup
pg_dump [database] > /backups/pre-migration-$(date +%Y%m%d-%H%M).sql

# 3. Apply the migration
\i /migrations/[YYYY-MM-DD-description].sql

# 4. Verify the migration
\d [table_name]
# Expected: new column/index should appear

# 5. Run smoke tests
./scripts/run-tests.ps1 -Stage Smoke
```

#### Rollback Script

> Every migration MUST have a tested rollback script.

```bash
# Rollback for migration [YYYY-MM-DD-description]
\i /migrations/rollback/[YYYY-MM-DD-rollback].sql

# Verify rollback
\d [table_name]
# Expected: new column/index should be gone

# Run smoke tests
./scripts/run-tests.ps1 -Stage Smoke
```

### Migration History

| Version | Date | Description | Rollback Script | Operational Window | Notes |
|---------|------|-------------|-----------------|-------------------|-------|
| [001] | YYYY-MM-DD | Initial schema | N/A | Initial setup | — |
| [002] | YYYY-MM-DD | Add [column] | [Link] | Sunday 02:00 UTC | Requires table rewrite; ~10 min lock |
| [003] | YYYY-MM-DD | Add index on [column] | [Link] | Any time | CONCURRENTLY; no lock |

### Tuning Notes

| Migration | Index Changes | Memory Grant Notes | CDC Notes |
|-----------|---------------|-------------------|-----------|
| [002] | New index on `[column]` | Increased work_mem to 256MB during migration | N/A |
| [003] | Composite index `[col1, col2]` | N/A | Enable CDC on `[table]` after migration |

### Data Backfill (for large migrations)

```bash
# For migrations affecting > 1M rows, use batched backfill:
# 1. Run backfill in batches of 10,000
# 2. Throttle: sleep 100ms between batches
# 3. Monitor replication lag: SELECT * FROM pg_stat_replication
# 4. If lag > 10s, pause and wait
```

---

## 3. Environment Configuration

### Environment Variables

| Name | Description | Default | Impact of Change | Required |
|------|-------------|---------|------------------|----------|
| `DATABASE_URL` | Primary DB connection string | — | Service cannot start without it | Yes |
| `DATABASE_POOL_SIZE` | Max DB connections | `20` | Increasing improves throughput | No |
| `REDIS_URL` | Cache connection string | `localhost:6379` | Cache disabled if unset | No |
| `KAFKA_BOOTSTRAP_SERVERS` | Kafka broker addresses | `localhost:9092` | Required for event processing | Yes |
| `LOG_LEVEL` | Logging verbosity | `Information` | `Debug` increases volume | No |

### Feature Flags

| Name | Description | Default | Impact of Enabling | Impact of Disabling |
|------|-------------|---------|---------------------|---------------------|
| `FEATURE_[NAME]` | [What it controls] | `false` | [Impact] | [Impact] |

### Configuration per Environment

| Variable | Production | Staging | Development |
|----------|------------|---------|-------------|
| `DATABASE_URL` | [Vault ref] | [Staging DB] | `localhost:5432/db` |
| `LOG_LEVEL` | `Warning` | `Information` | `Debug` |
| `RATE_LIMIT_MAX_REQUESTS` | `100` | `500` | `10000` |

---

## 4. Deployment Topology

### Infrastructure Diagram

```mermaid
graph TB
    LB[Load Balancer] --> Pod1[Pod 1<br/>Service Instance]
    LB --> Pod2[Pod 2<br/>Service Instance]
    LB --> Pod3[Pod 3<br/>Service Instance]
    Pod1 --> DB[(DB Primary)]
    Pod2 --> DB
    Pod3 --> DB
    DB --> Replica[(Read Replica)]
    Pod1 --> Redis[(Redis Cluster)]
    Pod2 --> Redis
    Pod3 --> Redis
    Pod1 --> Kafka[Kafka Cluster]
    Pod2 --> Kafka
    Pod3 --> Kafka
```

### Scaling Rules

| Metric | Scale Up | Scale Down | Min | Max |
|--------|----------|------------|-----|-----|
| CPU | > 70% for 3 min | < 30% for 10 min | 2 | 10 |
| Memory | > 80% for 3 min | < 50% for 10 min | 2 | 10 |
| Kafka consumer lag | > 1000 for 5 min | < 100 for 10 min | 2 | 10 |

### Health Checks

| Endpoint | Expected | Check Frequency |
|----------|----------|-----------------|
| `/health` | `200 {"status": "healthy"}` | Every 10s |
| `/health/db` | `200 {"status": "healthy"}` | Every 30s |
| `/health/kafka` | `200 {"status": "healthy"}` | Every 30s |

---

## 5. Changelog & PRs

- Changelog file: [Link to /CHANGELOG.md]
- Format: Keep a Changelog + Conventional Commits
- Every PR must update the `[Unreleased]` section
- On release, `[Unreleased]` becomes `[VERSION] - YYYY-MM-DD`

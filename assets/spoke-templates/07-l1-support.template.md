# L1 Support (24x7) — [SERVICE NAME]

> **Spoke Level — Section 07 (L1 Support)**
> **Divio Category:** How-To Guide
> **Primary Audience:** L1 Support (24x7)
> **Design Principle:** Direct and unambiguous. Built for system survival at 3:00 AM. No deep architectural context required.

Last reviewed: YYYY-MM-DD

---

## 1. Runbooks

> Copy-paste ready. Every command must be complete — no placeholders.

### Runbook Index

| # | Runbook | Symptom | Severity |
|---|---------|---------|----------|
| 001 | [High CPU](runbooks/rb-001-high-cpu.md) | CPU > 85% for 5 min | SEV2 |
| 002 | [Purge DLQ](runbooks/rb-002-dlq-purge.md) | DLQ depth > 1000 messages | SEV2 |
| 003 | [Pod CrashLoop](runbooks/rb-003-pod-crashloop.md) | Pod in CrashLoopBackOff | SEV1 |
| 004 | [Database Connection Exhaustion](runbooks/rb-004-db-conn-exhaustion.md) | DB pool exhausted | SEV1 |
| 005 | [Kafka Consumer Lag](runbooks/rb-005-kafka-lag.md) | Consumer lag > 10,000 | SEV2 |

> See `assets/runbook.template.md` for the runbook template.

---

## 2. Monitoring & Alerts

### Dashboard Links

| Dashboard | URL |
|-----------|-----|
| Service Overview | [Grafana / Datadog link] |
| API Latency | [Grafana / Datadog link] |
| Database Metrics | [Grafana / Datadog link] |
| Kafka Metrics | [Grafana / Datadog link] |
| Error Rate | [Grafana / Datadog link] |

### Alert Catalog

#### Alert: HighCPU-[SERVICE]

| Field | Value |
|-------|-------|
| **Alert Name** | `HighCPU-[SERVICE]` |
| **Trigger Condition** | CPU > 85% for 5 minutes |
| **Business Impact** | API latency degrades; requests may time out |
| **Immediate Actions** | 1. Check `/metrics` endpoint. 2. Scale out: `kubectl scale deploy/[service] --replicas=5`. 3. Check for runaway queries in DB dashboard. |
| **Dashboard** | [Link] |
| **Escalate to L2 if** | CPU remains > 85% after scaling, or latency P95 > 10s for 10 min |

#### Alert: HighMemory-[SERVICE]

| Field | Value |
|-------|-------|
| **Alert Name** | `HighMemory-[SERVICE]` |
| **Trigger Condition** | Memory > 90% for 3 minutes |
| **Business Impact** | Service may OOM-kill; requests will fail |
| **Immediate Actions** | 1. Check pod restarts: `kubectl get pods -l app=[service]`. 2. Scale out: `kubectl scale deploy/[service] --replicas=5`. 3. Check for memory leak: compare memory across pods. |
| **Dashboard** | [Link] |
| **Escalate to L2 if** | Memory remains > 90% after scaling, or pods are OOM-killing repeatedly |

#### Alert: HighErrorRate-[SERVICE]

| Field | Value |
|-------|-------|
| **Alert Name** | `HighErrorRate-[SERVICE]` |
| **Trigger Condition** | Error rate > 1% for 5 minutes |
| **Business Impact** | Users experiencing failures; data may be inconsistent |
| **Immediate Actions** | 1. Check recent deployments: `kubectl rollout history deploy/[service]`. 2. Check error logs: `kubectl logs -l app=[service] --tail=100 | grep ERROR`. 3. If recent deploy: rollback (see L2 Operations rollback procedure). |
| **Dashboard** | [Link] |
| **Escalate to L2 if** | Error rate > 5% or rollback does not resolve |

#### Alert: KafkaConsumerLag-[SERVICE]

| Field | Value |
|-------|-------|
| **Alert Name** | `KafkaConsumerLag-[SERVICE]` |
| **Trigger Condition** | Consumer lag > 10,000 messages for 5 minutes |
| **Business Impact** | Events are not being processed; downstream services may be stale |
| **Immediate Actions** | 1. Check consumer group: `kafka-consumer-groups --bootstrap-server [broker] --describe --group [group]`. 2. Scale consumers: `kubectl scale deploy/[service]-worker --replicas=5`. 3. Check for poison message in DLQ. |
| **Dashboard** | [Link] |
| **Escalate to L2 if** | Lag continues to increase after scaling, or DLQ depth > 1000 |

#### Alert: DBConnectionExhaustion-[SERVICE]

| Field | Value |
|-------|-------|
| **Alert Name** | `DBConnectionExhaustion-[SERVICE]` |
| **Trigger Condition** | DB connection pool > 90% for 3 minutes |
| **Business Impact** | New requests cannot connect to DB; all requests will fail |
| **Immediate Actions** | 1. Check active connections: `SELECT count(*) FROM pg_stat_activity WHERE state='active'`. 2. Kill long-running queries: `SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE state='active' AND query_start < now() - interval '5 minutes'`. 3. Scale out: `kubectl scale deploy/[service] --replicas=5`. |
| **Dashboard** | [Link] |
| **Escalate to L2 if** | Pool remains > 90% after killing long queries, or connections continue to grow |

---

## 3. Troubleshooting Decision Trees

### Symptom: API returning 500 errors

```
API returning 500 errors
├── Check health endpoint: GET /health
│   ├── 200 OK → API is up, check downstream
│   │   ├── Check DB connectivity: kubectl exec deploy/[service] -- pg_isready
│   │   │   ├── OK → Check for blocking locks: SELECT * FROM pg_locks WHERE NOT granted
│   │   │   │   ├── Found locks → Kill blocking PID: SELECT pg_terminate_backend([pid])
│   │   │   │   └── No locks → Check error logs: kubectl logs -l app=[service] --tail=100
│   │   │   └── FAIL → Escalate to L2 (DB team)
│   │   └── Check Kafka connectivity: kubectl exec deploy/[service] -- kafka-topics --bootstrap-server [broker] --list
│   │       ├── OK → Check error logs
│   │       └── FAIL → Escalate to L2 (Kafka team)
│   └── 503 → API is degraded
│       └── Check pod restarts: kubectl get pods -l app=[service]
│           ├── CrashLoopBackOff → See runbook rb-003
│           └── Running → Check recent deployment: kubectl rollout history deploy/[service]
│               └── Recent deploy → Rollback (see L2 Operations)
└── Timeout → Check network policies and service mesh
```

### Symptom: API returning 429 (Too Many Requests)

```
API returning 429
├── Is this expected? (High traffic event?)
│   ├── Yes → Increase rate limit temporarily: kubectl set env deploy/[service] RATE_LIMIT_MAX_REQUESTS=500
│   └── No → Check for runaway client
│       ├── Identify top IP: kubectl logs -l app=[service] --tail=1000 | grep "429" | awk '{print $NF}' | sort | uniq -c | sort -rn | head
│       └── Block IP at WAF / firewall level
```

### Symptom: Events not being processed

```
Events not being processed
├── Check consumer lag: kafka-consumer-groups --bootstrap-server [broker] --describe --group [group]
│   ├── Lag > 0 → Check consumer pods
│   │   ├── Pods running → Check consumer logs: kubectl logs -l app=[service]-worker --tail=100
│   │   │   ├── Errors → See runbook for specific error
│   │   │   └── No errors → Scale consumers: kubectl scale deploy/[service]-worker --replicas=5
│   │   └── Pods not running → See runbook rb-003
│   └── Lag = 0 → Check if producer is publishing
│       └── Check topic: kafka-console-consumer --bootstrap-server [broker] --topic [topic] --max-messages 5
│           ├── Messages arriving → Check consumer logic
│           └── No messages → Escalate to L2 (producer service)
```

---

## 4. Escalation Matrix

### Severity Levels

| Severity | Response Time | Escalate To | Conditions |
|----------|---------------|-------------|------------|
| **SEV1** (Critical) | 5 min | L2 On-call + L3 Core Squad | Service down, data loss risk, all users affected |
| **SEV2** (High) | 15 min | L2 On-call | Major feature degraded, no workaround, many users affected |
| **SEV3** (Medium) | 1 hour | L2 On-call (business hours) | Minor feature degraded, workaround exists |
| **SEV4** (Low) | 1 business day | Squad via ticket | Cosmetic, non-impacting |

### Contact Details

| Role | Contact Method | Details |
|------|---------------|---------|
| L1 Support Lead | Phone | [+1-XXX-XXX-XXXX] |
| L1 Support Lead | Slack | [#l1-support] |
| L2 Operations On-call | PagerDuty | [PagerDuty schedule link] |
| L2 Operations On-call | Phone | [+1-XXX-XXX-XXXX] |
| L3 Core Squad | PagerDuty | [PagerDuty schedule link] |
| Squad Lead | Slack | [#squad-[service]] |
| Architecture Council | Slack | [#architecture] |

### Escalation Conditions

| When | Escalate To | How |
|------|-------------|-----|
| Runbook steps do not resolve the issue | L2 On-call | PagerDuty: [link] |
| Data loss is occurring or imminent | L2 On-call + L3 Core Squad | Phone + PagerDuty |
| Issue affects multiple services | L2 On-call + Architecture Council | PagerDuty + Slack #architecture |
| Security incident (breach, leak) | Security Team + L2 On-call | Phone + PagerDuty |
| Runbook does not cover the symptom | L2 On-call | PagerDuty: [link] |

### SLA for Escalation

| Escalation | L2 Response Time | L3 Response Time |
|------------|------------------|------------------|
| SEV1 | 5 min | 15 min |
| SEV2 | 15 min | 1 hour |
| SEV3 | 1 hour (business hours) | 4 hours (business hours) |
| SEV4 | 1 business day | 2 business days |

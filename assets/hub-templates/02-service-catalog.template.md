# Service Catalog

> **Hub Level — Section 02**
> **Owner:** Platform Team
> **Update cadence:** Auto-updated from Spoke metadata; manual review monthly

Last reviewed: YYYY-MM-DD

---

## Active Services

| Service | Squad | Repo | Status | API Endpoint | Docs |
|---------|-------|------|--------|--------------|------|
| [Service Name] | [Squad] | [Repo URL] | Production | [API URL] | [Link to Spoke /docs/00-Home] |
| [Service Name] | [Squad] | [Repo URL] | Production | [API URL] | [Link to Spoke /docs/00-Home] |
| [Service Name] | [Squad] | [Repo URL] | Staging | [API URL] | [Link to Spoke /docs/00-Home] |
| [Service Name] | [Squad] | [Repo URL] | Deprecated | [API URL] | [Link to Spoke /docs/00-Home] |

---

## Service Details

### [Service Name]

| Field | Value |
|-------|-------|
| **Service Name** | [Name] |
| **Description** | [1-2 sentence description] |
| **Squad** | [Squad name] |
| **Repo URL** | [GitHub URL] |
| **Status** | Production / Staging / Deprecated |
| **API Endpoint** | [URL] |
| **API Spec** | [Link to OpenAPI/AsyncAPI] |
| **Stack** | [Language, framework, DB, broker] |
| **Dependencies** | [List of dependent services and infrastructure] |
| **Spoke Docs** | [Link to /docs/00-Home] |
| **On-call Schedule** | [PagerDuty link] |
| **Last Deployed** | [YYYY-MM-DD] |
| **SLA** | [e.g., 99.9% uptime] |

### [Service Name]

[Repeat the above table for each service]

---

## Service Dependency Map

```
[Service A] --> [Service B]
[Service A] --> [PostgreSQL]
[Service A] --> [Kafka]
[Service B] --> [Redis]
[Service B] --> [Service C]
```

> Use Mermaid or a diagram tool for a visual dependency map.

---

## Deprecated Services

| Service | Squad | Deprecation Date | Sunset Date | Replacement |
|---------|-------|------------------|-------------|-------------|
| [Service Name] | [Squad] | [YYYY-MM-DD] | [YYYY-MM-DD] | [Replacement Service] |

---

## Squad Ownership

| Squad | Services | Team Lead | On-call | Slack Channel |
|-------|----------|-----------|---------|---------------|
| [Squad] | [Service 1, Service 2] | [Name] | [PagerDuty link] | [#squad-channel] |
| [Squad] | [Service 3] | [Name] | [PagerDuty link] | [#squad-channel] |

---

## Infrastructure

| Component | Technology | Owner | Endpoint | Docs |
|-----------|------------|-------|----------|------|
| Kafka Cluster | Confluent Kafka | Platform Team | [Broker URL] | [Link] |
| PostgreSQL (prod) | PostgreSQL 16 | Platform Team | [DB URL] | [Link] |
| Redis Cluster | Redis 7 | Platform Team | [Redis URL] | [Link] |
| Kubernetes Cluster | EKS / AKS / GKE | Platform Team | [API URL] | [Link] |
| Grafana | Grafana | Platform Team | [URL] | [Link] |
| PagerDuty | PagerDuty | Platform Team | [URL] | [Link] |

---

## Spoke Metadata Format

Each Spoke must include a `docs/meta.json` file with the following structure. The Service Catalog is auto-generated from these files.

```json
{
  "serviceName": "Order Service",
  "description": "Manages customer orders, including creation, tracking, and cancellation.",
  "squad": "Commerce",
  "repoUrl": "https://github.com/org/order-service",
  "apiEndpoints": [
    "https://api.example.com/orders",
    "https://api.example.com/orders/{id}"
  ],
  "apiSpec": "https://api.example.com/swagger/v1/swagger.json",
  "status": "production",
  "stack": {
    "language": "C#",
    "framework": ".NET 8 ASP.NET Core",
    "database": "PostgreSQL 16",
    "broker": "Kafka"
  },
  "dependencies": [
    "Payment Service",
    "Inventory Service",
    "PostgreSQL",
    "Kafka",
    "Redis"
  ],
  "oncallSchedule": "https://example.pagerduty.com/schedules/ABC123",
  "lastDeployed": "2026-08-10",
  "sla": "99.9%"
}
```

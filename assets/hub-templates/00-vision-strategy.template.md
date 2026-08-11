# Vision & Strategy

> **Hub Level — Section 00**
> **Owner:** Architecture Council
> **Review cadence:** Quarterly

Last reviewed: YYYY-MM-DD

---

## 1. Technology Roadmap

### 1-Year Horizon

| Initiative | Status | Owner | Target Date |
|------------|--------|-------|-------------|
| [Initiative 1] | [Planned / In Progress / Done] | [Squad] | [YYYY-MM] |
| [Initiative 2] | [Planned / In Progress / Done] | [Squad] | [YYYY-MM] |
| [Initiative 3] | [Planned / In Progress / Done] | [Squad] | [YYYY-MM] |

### 2-Year Horizon

| Initiative | Status | Owner | Notes |
|------------|--------|-------|-------|
| [Initiative 1] | [Exploring / Planned] | [Squad] | [Notes] |
| [Initiative 2] | [Exploring / Planned] | [Squad] | [Notes] |

---

## 2. Team Topologies

> Based on [Team Topologies](https://teamtopologies.com/) by Matthew Skelton and Manuel Pais.

### Team Types

| Team | Type | Mission | Services Owned |
|------|------|---------|----------------|
| [Team 1] | Stream-aligned | [Mission statement] | [Service names] |
| [Team 2] | Platform | [Mission statement] | [Platform components] |
| [Team 3] | Enabling | [Mission statement] | (no services — enables other teams) |
| [Team 4] | Complicated-subsystem | [Mission statement] | [Specialized service] |

### Interaction Modes

| From | To | Mode | Purpose |
|------|----|------|---------|
| [Stream-aligned team] | [Platform team] | X-as-a-Service | Consuming platform capabilities |
| [Stream-aligned team] | [Enabling team] | Collaboration | Skill transfer / coaching |
| [Stream-aligned team] | [Stream-aligned team] | Collaboration | Cross-service integration |

---

## 3. Overarching Principles

### API First

- All services expose their contracts before implementation.
- OpenAPI (REST) or AsyncAPI (events) specs are versioned in the repo.
- Breaking changes require a new API version (v1 → v2).

### Event-Driven

- Services communicate via events for asynchronous flows.
- Kafka is the standard event broker (see Tech Radar).
- Events are schema-versioned using [Schema Registry / Avro / Protobuf].

### Cloud-Native

- Services are containerized and orchestrated (Kubernetes / ECS).
- State is externalized (databases, caches, message brokers — not in-memory).
- Configuration is via environment variables, not files.

### Observability

- All services emit structured logs (JSON with correlation IDs).
- All services expose `/health` endpoints.
- Distributed tracing via OpenTelemetry.
- Metrics exposed in Prometheus format.

### Security by Default

- All APIs require authentication (JWT or API Key).
- Secrets are stored in [Vault / AWS Secrets Manager / K8s Secrets].
- OWASP API Top 10 risks are tested before every release.

---

## 4. Strategic Initiatives

### Current Quarter

| Initiative | Objective | Key Results | Status |
|------------|-----------|-------------|--------|
| [Initiative] | [Objective] | [KR1, KR2, KR3] | [On Track / At Risk / Off Track] |

### Next Quarter

| Initiative | Objective | Key Results | Status |
|------------|-----------|-------------|--------|
| [Initiative] | [Objective] | [KR1, KR2, KR3] | [Planned] |

---

## 5. Organization-Level SLOs

| SLO | Target | Alert Threshold | Owner |
|-----|--------|-----------------|-------|
| Availability (all services) | 99.9% | < 99.5% for 5 min | Platform Team |
| P95 latency (all APIs) | < 2s | > 5s for 5 min | Service Squads |
| Error rate (all APIs) | < 0.1% | > 1% for 5 min | Service Squads |
| Deployment frequency | > 1 per week per squad | < 1 per month | Squad Leads |
| Mean Time to Recovery (MTTR) | < 30 min | > 2 hours | L2 Operations |

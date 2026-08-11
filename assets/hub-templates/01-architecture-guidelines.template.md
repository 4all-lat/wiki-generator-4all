# Architecture Guidelines

> **Hub Level — Section 01**
> **Owner:** Architecture Council
> **Review cadence:** Monthly

Last reviewed: YYYY-MM-DD

---

## 1. Approved Design Patterns

### Microservices

| Pattern | Status | When to Use | When NOT to Use |
|---------|--------|-------------|-----------------|
| API Gateway | Approved | Multiple services need a single entry point | Single-service deployments |
| Service Discovery | Approved | Dynamic service instances (K8s) | Fixed-IP deployments |
| Circuit Breaker | Approved | Synchronous calls to external services | Asynchronous (event-driven) communication |
| Outbox Pattern | Approved | Atomic DB write + event publishing | Non-transactional systems |
| CQRS | Approved | Read-heavy services with complex queries | Simple CRUD services |
| Saga Pattern | Hold | Use Outbox Pattern instead (see ADR-007) | — |

### Event-Driven

| Pattern | Status | When to Use | When NOT to Use |
|---------|--------|-------------|-----------------|
| Event Sourcing | Trial | Audit-heavy domains (financial) | Simple CRUD domains |
| CQRS with Events | Approved | Complex read models | Simple read models |
| Dead Letter Queue | Approved | All Kafka consumers | — |
| Idempotent Consumer | Approved | All event consumers (required) | — |

### Data

| Pattern | Status | When to Use | When NOT to Use |
|---------|--------|-------------|-----------------|
| Database per Service | Approved | All microservices | Monolithic deployments |
| Shared Database | Hold | Only for legacy migration | New microservices |
| Read Replica | Approved | Read-heavy services | Write-heavy services |
| Caching (Redis) | Approved | Hot data with low change rate | Data with high change rate |

---

## 2. Integration Standards

### REST API

- **Versioning:** URL-based (`/api/v1/...`). Bump version on breaking changes.
- **Naming:** Plural nouns (`/orders`, not `/order`). Kebab-case for paths.
- **Status codes:** 200 (OK), 201 (Created), 204 (No Content), 400 (Bad Request), 401 (Unauthorized), 403 (Forbidden), 404 (Not Found), 409 (Conflict), 429 (Too Many Requests), 500 (Internal Server Error).
- **Error format:** `{ "error": "Short message", "details": "Optional details" }` — never include stack traces.
- **Pagination:** `page` + `pageSize` query params. Cap `pageSize` at 100.
- **Auth:** JWT Bearer or API Key (`X-API-Key` header or `Authorization: Bearer sk_...`).

### Event Schema

- **Broker:** Apache Kafka (see Tech Radar).
- **Topic naming:** `{service-name}.{event-name}` (e.g., `order-service.order-created`).
- **Schema:** Avro via Schema Registry. Schema versioning is mandatory.
- **Event ID:** UUID v4. Consumers must be idempotent (check event ID).
- **Correlation ID:** Propagated in event headers for distributed tracing.
- **DLQ:** `{service-name}.DLQ` topic for failed messages.

### Messaging

- **At-least-once delivery:** All consumers must be idempotent.
- **Exactly-once:** Not supported by Kafka. Use transactional outbox + idempotent consumer.
- **Ordering:** Use partition keys for events that must be ordered (e.g., `orderId`).
- **Retention:** Default 7 days. Adjust per topic as needed.

---

## 3. Tech Radar

> Based on the [ThoughtWorks Technology Radar](https://www.thoughtworks.com/radar) format.

### Adopt

| Technology | Category | Notes |
|------------|----------|-------|
| .NET 8 | Language & Framework | Standard for new API services |
| PostgreSQL | Data | Default relational database |
| Kafka | Messaging | Standard event broker |
| Redis | Data | Standard cache |
| OpenTelemetry | Observability | Standard for distributed tracing |
| Docker + Kubernetes | Platform | Standard container orchestration |
| xUnit + FluentAssertions | Testing | Standard test framework |

### Trial

| Technology | Category | Notes |
|------------|----------|-------|
| Event Sourcing | Pattern | Testing in financial domains |
| gRPC | Communication | Evaluating for internal service-to-service |
| Debezium CDC | Data | Evaluating for outbox relay |
| Dapr | Platform | Evaluating for distributed application runtime |

### Assess

| Technology | Category | Notes |
|------------|----------|-------|
| Rust | Language | Evaluating for high-performance services |
| ClickHouse | Data | Evaluating for analytics workloads |
| Temporal | Framework | Evaluating for workflow orchestration |

### Hold

| Technology | Category | Notes | Alternative |
|------------|----------|-------|-------------|
| Saga Pattern | Pattern | Too complex; compensation failures in prod | Outbox Pattern |
| Shared Database | Pattern | Couples services | Database per Service |
| WCF | Framework | Legacy; no new projects | ASP.NET Core |
| SOAP | Protocol | Legacy; no new projects | REST / gRPC |
| MongoDB | Data | Not approved for new projects | PostgreSQL |

---

## 4. Security Baselines

### Authentication

- **JWT Bearer:** Standard for user-facing APIs. `ClockSkew = TimeSpan.Zero` — servers must be NTP-synced.
- **API Key:** For service-to-service. `X-API-Key` header or `Authorization: Bearer sk_...`.
- **Dual auth:** APIs may accept both JWT and API Key via a `JwtOrApiKey` policy.

### Authorization

- **RBAC:** Role-based access control for all endpoints.
- **Tenant isolation:** Multi-tenant services must enforce tenant isolation at the data layer (not just API layer).
- **Feature gating:** `[TenantFeature("FeatureName")]` pattern for per-tenant feature flags.

### Secrets Management

- **Vault:** [HashiCorp Vault / AWS Secrets Manager / K8s Secrets] — never in code or config files.
- **Rotation:** Secrets must be rotated every [90 days]. Document rotation procedure in Spoke `04-Security`.
- **No secrets in Git:** `appsettings.Production.json` must not contain real credentials. Use env vars or vault.

### Encryption

- **In transit:** TLS 1.2+ for all communications.
- **At rest:** Database encryption enabled (TDE or cloud provider encryption).
- **JWT signing:** HMAC-SHA256 with a secret from vault, or RS256 with a key from vault.

---

## 5. Data Governance

### Storage Standards

| Data Type | Approved Storage | Notes |
|-----------|------------------|-------|
| Transactional | PostgreSQL | Default for OLTP |
| Cache | Redis | TTL required; no persistent data |
| Events | Kafka | Retention: 7 days default |
| Files / Blobs | [S3 / Azure Blob] | Not in database |
| Search | [Elasticsearch / OpenSearch] | For full-text search only |
| Time-series | [InfluxDB / Prometheus] | For metrics |

### Retention Policies

| Data Type | Retention | Notes |
|-----------|-----------|-------|
| Transactional data | [7 years] | Compliance requirement |
| Logs | [90 days] | Hot: 30 days, Cold: 90 days |
| Events (Kafka) | 7 days | Adjust per topic |
| Metrics | [1 year] | Downsampled after 30 days |
| Audit trail | [7 years] | Immutable |

### PII Handling

- PII fields are documented in each Spoke's `04-Security` section.
- PII is encrypted at rest.
- PII is masked in logs (e.g., `***-**-1234` for SSN).
- GDPR right-to-be-forgotten: documented procedure per service.

---

## 6. Architecture Decision Records (Hub-Level)

ADRs promoted from Spokes that affect global standards:

| # | Title | Status | Date | Source Spoke |
|---|-------|--------|------|-------------|
| 001 | [Title] | Accepted | YYYY-MM-DD | [Service Name] |
| 002 | [Title] | Accepted | YYYY-MM-DD | [Service Name] |

See `adrs/` folder for full ADR documents.

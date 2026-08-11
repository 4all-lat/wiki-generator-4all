# Technical Reference — [SERVICE NAME]

> **Spoke Level — Section 03 (Technical)**
> **Divio Category:** Reference
> **Primary Audience:** Dev, L2 Operations

Last reviewed: YYYY-MM-DD

---

## 1. API Contracts

### REST API

| Method | Path | Description | Auth | Rate Limited |
|--------|------|-------------|------|--------------|
| GET | `/api/v1/[resource]` | List [resource] with pagination | JWT / API Key | Yes ([N]/[X]s) |
| GET | `/api/v1/[resource]/{id}` | Get a single [resource] | JWT / API Key | Yes ([N]/[X]s) |
| POST | `/api/v1/[resource]` | Create a new [resource] | JWT (Admin) | Yes ([N]/[X]s) |
| PUT | `/api/v1/[resource]/{id}` | Update a [resource] | JWT (Admin) | Yes ([N]/[X]s) |
| DELETE | `/api/v1/[resource]/{id}` | Delete a [resource] | JWT (Admin) | Yes ([N]/[X]s) |
| GET | `/health` | Health check | None | No |

**OpenAPI Spec:** [Link to swagger.json or file path]
**Swagger UI:** [URL]

### Async API (if event-driven)

| Topic | Event | Direction | Schema |
|-------|-------|-----------|--------|
| `[service].[event-name]` | [Event description] | Produced | [Link to schema] |
| `[service].[event-name]` | [Event description] | Consumed | [Link to schema] |

**AsyncAPI Spec:** [Link to asyncapi.yaml or file path]

---

## 2. Environment Variables

| Name | Description | Default | Impact of Change | Required |
|------|-------------|---------|------------------|----------|
| `DATABASE_URL` | Primary database connection string | — | Service cannot start without it | Yes |
| `DATABASE_POOL_SIZE` | Max connections in the pool | `20` | Increasing improves throughput; decreasing saves resources | No |
| `REDIS_URL` | Cache connection string | `localhost:6379` | Cache disabled if unset; performance degrades | No |
| `KAFKA_BOOTSTRAP_SERVERS` | Kafka broker addresses | `localhost:9092` | Service cannot process events without it | Yes |
| `JWT_SECRET` | Secret key for JWT signing | — | Changing it invalidates all existing tokens | Yes |
| `LOG_LEVEL` | Logging verbosity | `Information` | `Debug` increases volume; `Warning` reduces detail | No |
| `RATE_LIMIT_MAX_REQUESTS` | Max requests per window | `100` | Lowering protects the service; raising allows more traffic | No |
| `RATE_LIMIT_WINDOW_SECONDS` | Rate limit window duration | `60` | Adjust with `RATE_LIMIT_MAX_REQUESTS` | No |

> See also: `assets/env-var-matrix.template.md` for the full template.

---

## 3. Feature Flags

| Name | Description | Default | Impact of Enabling | Impact of Disabling |
|------|-------------|---------|---------------------|---------------------|
| `FEATURE_[NAME]` | [What this flag controls] | `false` | [What happens when enabled] | [What happens when disabled] |
| `FEATURE_[NAME]` | [What this flag controls] | `true` | [What happens when enabled] | [What happens when disabled] |

---

## 4. Dependencies

### External Services

| Service | Protocol | Purpose | Required? |
|---------|----------|---------|-----------|
| [Service 1] | HTTP / gRPC | [Purpose] | Yes |
| [Service 2] | Kafka | [Purpose] | No (degrades gracefully) |

### Libraries

| Library | Version | Purpose | License |
|---------|---------|---------|---------|
| [Library 1] | [X.Y.Z] | [Purpose] | [MIT / Apache 2.0 / ...] |
| [Library 2] | [X.Y.Z] | [Purpose] | [License] |

---

## 5. Data Model

### ER Diagram

```mermaid
erDiagram
    ENTITY_A ||--o{ ENTITY_B : "has many"
    ENTITY_A {
        uuid id PK
        string name
        datetime createdAt
    }
    ENTITY_B {
        uuid id PK
        uuid entityAId FK
        string value
    }
```

### Tables

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `[table_1]` | [Purpose] | [id, name, created_at] |
| `[table_2]` | [Purpose] | [id, entity_a_id, value] |

### Migration History

| Version | Date | Description | Rollback Script |
|---------|------|-------------|-----------------|
| [001] | YYYY-MM-DD | [Initial schema] | [Link] |
| [002] | YYYY-MM-DD | [Add column X] | [Link] |

> See `06-l2-operations/db-migrations.md` for migration procedures.

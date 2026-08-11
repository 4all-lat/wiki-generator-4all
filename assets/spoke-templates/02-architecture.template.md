# Architecture — [SERVICE NAME]

> **Spoke Level — Section 02 (Architecture)**
> **Divio Category:** Explanation
> **Primary Audience:** Dev, L2 Operations
> **Standards:** arc42 + C4 Model + ADRs

Last reviewed: YYYY-MM-DD

---

## arc42 Sections

### 1. Introduction and Goals

[What this service does, its primary goals, and key quality attributes.]

### 2. Constraints

| Type | Constraint |
|------|-----------|
| Technical | [e.g., Must run on .NET 8, must use PostgreSQL] |
| Organizational | [e.g., Squad of 4 developers] |
| Compliance | [e.g., PCI-DSS for payment data] |

### 4. Solution Strategy

[High-level approach: patterns used, key technology choices, architectural style.]

---

## C4 Diagrams

### Level 1: System Context

[Mermaid diagram showing the system in its environment.]

```mermaid
graph TB
    Customer[Customer] -->|HTTP| Service[SERVICE NAME]
    Service -->|HTTP| ExternalAPI[External API]
    Service -->|TCP| DB[(Database)]
```

| Element | Description |
|---------|-------------|
| [Element] | [Description] |

### Level 2: Container

[Mermaid diagram showing high-level technical components.]

```mermaid
graph TB
    API[API Layer<br/>Framework] -->|ORM| DB[(Database<br/>Version)]
    API -->|publishes| Broker[Message Broker]
    Worker[Background Worker<br/>Framework] -->|consumes| Broker
    API -->|caches| Cache[(Cache)]
```

| Container | Technology | Responsibility |
|-----------|------------|----------------|
| [Container] | [Tech] | [Responsibility] |

### Level 3: Component (optional)

[Mermaid diagram showing internal structure of the API container.]

```mermaid
graph TB
    Controller[Controller] -->|calls| IService[Interface]
    IService -->|impl| Service[Service]
    Service -->|calls| IRepo[Interface]
    IRepo -->|impl| Repo[Repository]
```

---

## arc42 Sections (continued)

### 6. Runtime View

[Sequence diagrams for key scenarios.]

```mermaid
sequenceDiagram
    participant C as Client
    participant A as API
    participant D as Database
    C->>A: POST /resource
    A->>D: INSERT
    D-->>A: Success
    A-->>C: 201 Created
```

### 7. Deployment View

```mermaid
graph TB
    LB[Load Balancer] --> Pod1[Pod 1]
    LB --> Pod2[Pod 2]
    Pod1 --> DB[(Database Primary)]
    Pod2 --> DB
    DB --> Replica[(Read Replica)]
```

| Environment | URL | Purpose |
|-------------|-----|---------|
| Production | [URL] | Live traffic |
| Staging | [URL] | Pre-prod testing |
| Development | [URL] | Dev testing |

### 8. Cross-cutting Concepts

#### Logging
[How logging is structured, where logs go, correlation IDs.]

#### Error Handling
[How errors are handled, error response format, global exception middleware.]

#### Security
[Auth mechanism, RBAC approach, secret management.]

#### Configuration
[How config is loaded, env vars, feature flags.]

### 10. Quality Requirements

| Quality Attribute | Target | How Verified |
|-------------------|--------|--------------|
| Performance (P95) | < [X]s | [Load tests] |
| Availability | [X]% | [Uptime monitoring] |
| Security | OWASP API Top 10 | [Security test suite] |

### 11. Risks and Technical Debt

| Risk/Debt | Impact | Mitigation | Priority |
|-----------|--------|------------|----------|
| [Risk 1] | [Impact] | [Mitigation] | [High/Medium/Low] |

### 12. Glossary

| Term | Definition |
|------|------------|
| [Term] | [Definition] |

---

## Architecture Decision Records (ADRs)

### ADR Index

| # | Title | Status | Date |
|---|-------|--------|------|
| 001 | [Title] | Accepted | YYYY-MM-DD |
| 002 | [Title] | Accepted | YYYY-MM-DD |

See `adrs/` folder for full ADR documents.

---

## Hub Reference

Architecture guidelines: [Link to Hub/01-Architecture-Guidelines]

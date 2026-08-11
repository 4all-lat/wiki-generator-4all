# C4 Model & arc42 — Deep Dive

This document covers the C4 Model (4 levels of architecture diagrams) and arc42 (12 sections for architecture documentation), and how to integrate them in the Spoke `02-Architecture` section.

## C4 Model

The C4 Model is a framework for visualizing software architecture at multiple levels of abstraction, created by Simon Brown. Think of it as Google Maps for your codebase: you can zoom in from a world view to a street view.

### The Four Levels

```
Level 1: Context     ← System in its environment (for everyone)
Level 2: Container   ← High-level technical components (for devs, L2)
Level 3: Component   ← Internal structure of a container (for devs)
Level 4: Code        ← Class/package detail (optional, usually auto-generated)
```

### Level 1: System Context

**Audience:** All (business stakeholders, Dev, L2, L1)

**What it shows:**
- The system being described (center)
- External users and their roles
- External systems the system interacts with
- Boundaries of the system

**When to use:** Always. This is the starting point for understanding any system.

**Example (Mermaid):**

```mermaid
graph TB
    Customer[Customer] -->|places order| OrderService[Order Service]
    OrderService -->|charges| PaymentGateway[Payment Gateway]
    OrderService -->|checks stock| InventoryService[Inventory Service]
    OrderService -->|stores| PostgreSQL[(PostgreSQL)]
    OrderService -->|publishes events| Kafka[Kafka]
    AnalyticsTeam[Analytics Team] -->|consumes events| Kafka
```

**Template fields:**
- System name and description
- External actors (users, other systems)
- Interactions (what flows between them)
- System boundary

### Level 2: Container

**Audience:** Dev, L2 Operations

**What it shows:**
- High-level technical components (containers): web apps, APIs, databases, message brokers, CLI tools
- Technology choices for each container
- Inter-container communication

**Note:** "Container" here means a deployable unit (e.g., a Spring Boot app, a React SPA, a PostgreSQL database), NOT a Docker container.

**When to use:** For any system with more than one deployable component.

**Example (Mermaid):**

```mermaid
graph TB
    SPA[React SPA<br/>TypeScript] -->|HTTPS| API[Order API<br/>.NET 8 ASP.NET Core]
    API -->|EF Core| DB[(PostgreSQL 16<br/>order_service_db)]
    API -->|publishes| Kafka[Kafka<br/>order-events topic]
    API -->|caches| Redis[(Redis 7<br/>cache)]
    Worker[Order Worker<br/>.NET 8 Worker Service] -->|consumes| Kafka
    Worker -->|reads/writes| DB
```

**Template fields per container:**
- Name
- Technology (language, framework, version)
- Responsibility (1-2 sentences)
- Communication protocols (HTTP, gRPC, Kafka, etc.)

### Level 3: Component

**Audience:** Dev

**What it shows:**
- Internal structure of a single container
- Components (classes, modules, interfaces, packages)
- Relationships between components
- Technology and patterns used

**When to use:** For complex containers. Optional for small services with a simple structure.

**Example (Mermaid):**

```mermaid
graph TB
    Controller[OrdersController] -->|calls| IService[IOrderService]
    IService -->|implemented by| Service[OrderService]
    Service -->|calls| IRepo[IOrderRepository]
    IRepo -->|implemented by| Repo[OrderRepository]
    Repo -->|queries| DbContext[ApplicationDbContext]
    Service -->|publishes| IEventBus[IEventBus]
    IEventBus -->|implemented by| KafkaBus[KafkaEventBus]
```

**Template fields per component:**
- Name
- Type (controller, service, repository, etc.)
- Responsibility
- Technology (framework, library)
- Interfaces implemented

### Level 4: Code

**Audience:** Dev (rarely needed)

**What it shows:**
- Class-level detail (UML class diagram)
- Package structure

**When to use:** Almost never manually. Usually auto-generated from code by IDE tools. Only for critical algorithms or complex class hierarchies.

**Recommendation:** Skip this level unless specifically requested. The code itself is the source of truth at this granularity.

---

## Diagram Tools

| Tool | Format | Pros | Cons |
|------|--------|------|------|
| **Mermaid** | Text (inline markdown) | Renders in GitHub/GitLab/Notion; version-controlled; easy to edit | Limited styling; no drag-and-drop |
| **PlantUML** | Text (`.puml` files) | Powerful; version-controlled; C4 macros available | Requires server/plugin to render |
| **Structurizr** | Text + DSL | Built for C4; workspaces version-controlled; exports to multiple formats | Learning curve; requires tooling |
| **Excalidraw** | Visual (`.excalidraw` files) | Hand-drawn style; great for whiteboard sessions; files are JSON | Not text-based; harder to diff |
| **Draw.io / diagrams.net** | Visual (XML) | Free; integrates with Confluence/Google Drive | Not version-friendly (XML is noisy) |

**Recommendation:** Use **Mermaid** for Context and Container diagrams (they render natively in GitHub). Use **PlantUML** or **Structurizr** for Component diagrams (more expressive). Use **Excalidraw** for exploratory/whiteboard sessions.

---

## arc42

arc42 is a template for architecture documentation, created by Gernot Starke and Peter Hruschka. It defines 12 sections that cover all aspects of a software architecture.

### The 12 Sections

| # | Section | Question it answers | Required? |
|---|---------|---------------------|-----------|
| 1 | Introduction and Goals | What are the goals and constraints? | Yes |
| 2 | Constraints | What technical and organizational constraints exist? | Yes |
| 3 | Context and Scope | How does the system interact with its environment? | Yes (maps to C4 Context) |
| 4 | Solution Strategy | What is the high-level approach? | Yes |
| 5 | Building Block View | What are the main components and their relationships? | Yes (maps to C4 Container/Component) |
| 6 | Runtime View | What happens at runtime for key scenarios? | Yes (sequence diagrams) |
| 7 | Deployment View | How is the system deployed? | Yes (for L2 Operations) |
| 8 | Cross-cutting Concepts | How are logging, security, error handling handled? | Yes |
| 9 | Architecture Decisions | What key decisions were made? | Yes (links to ADRs) |
| 10 | Quality Requirements | What non-functional requirements must be met? | Yes |
| 11 | Risks and Technical Debt | What known risks and debt exist? | Recommended |
| 12 | Glossary | What do domain terms mean? | Yes |

### How arc42 Maps to C4

| arc42 Section | C4 Level |
|---------------|----------|
| 3. Context and Scope | Level 1: System Context |
| 5. Building Block View | Level 2: Container + Level 3: Component |
| 6. Runtime View | (Sequence diagrams, not C4) |
| 7. Deployment View | (Deployment diagram, not C4) |

**Integration approach:** Use C4 diagrams to visualize sections 3 and 5 of arc42. The other arc42 sections complement C4 with narrative, runtime, deployment, and cross-cutting information that diagrams alone cannot convey.

---

## Spoke 02-Architecture Structure

Here is how to organize the `02-Architecture` section of a Spoke, integrating C4 and arc42:

```
docs/02-architecture/
  README.md                 # arc42 sections 1-2, 4, 8-12 (narrative)
  c4-context.md             # C4 Level 1 + arc42 section 3
  c4-container.md           # C4 Level 2 + arc42 section 5 (high-level)
  c4-component.md           # C4 Level 3 + arc42 section 5 (detailed)
  runtime-view.md           # arc42 section 6 (sequence diagrams)
  deployment-view.md        # arc42 section 7 (deployment diagram)
  adrs/
    ADR-001-short-title.md
    ADR-002-another-decision.md
```

### README.md (arc42 narrative sections)

```markdown
# Architecture — [Service Name]

Last reviewed: YYYY-MM-DD

## 1. Introduction and Goals

[Brief description of the service's purpose and primary goals.]

## 2. Constraints

- [Technical constraints: language, framework, infrastructure]
- [Organizational constraints: team size, compliance requirements]
- [Budget/time constraints if applicable]

## 4. Solution Strategy

[High-level approach: patterns used, key technology choices, architectural style.]

## 8. Cross-cutting Concepts

### Logging
[How logging is structured, where logs go, correlation IDs.]

### Error Handling
[How errors are handled, error response format, global exception middleware.]

### Security
[Auth mechanism, RBAC approach, secret management.]

### Configuration
[How config is loaded, env vars, feature flags.]

## 9. Architecture Decisions

See [ADRs index](adrs/) for all architecture decisions.

Key decisions:
- [ADR-001: ...]
- [ADR-002: ...]

## 10. Quality Requirements

| Quality Attribute | Target | How Verified |
|-------------------|--------|--------------|
| Performance (P95) | < 2s | Load tests in CI |
| Availability | 99.9% | Uptime monitoring |
| Security | OWASP API Top 10 | Security test suite |

## 11. Risks and Technical Debt

| Risk/Debt | Impact | Mitigation | Priority |
|-----------|--------|------------|----------|
| [Risk 1] | [Impact] | [Mitigation] | [Priority] |

## 12. Glossary

| Term | Definition |
|------|------------|
| [Term] | [Definition] |
```

### c4-context.md

```markdown
# C4 Context Diagram — [Service Name]

## System Context

[Mermaid diagram]

## Description

| Element | Description |
|---------|-------------|
| [Actor/System] | [Description] |

## Interactions

| From | To | Protocol | Description |
|------|----|----------|-------------|
| [From] | [To] | [Protocol] | [Description] |
```

### c4-container.md

```markdown
# C4 Container Diagram — [Service Name]

## Containers

[Mermaid diagram]

## Container Descriptions

| Container | Technology | Responsibility |
|-----------|------------|----------------|
| [Name] | [Tech] | [Responsibility] |

## Communication

| From | To | Protocol | Description |
|------|----|----------|-------------|
| [From] | [To] | [Protocol] | [Description] |
```

### runtime-view.md

```markdown
# Runtime View — [Service Name]

## Scenario 1: [Name]

[Mermaid sequence diagram]

## Scenario 2: [Name]

[Mermaid sequence diagram]
```

### deployment-view.md

```markdown
# Deployment View — [Service Name]

## Deployment Diagram

[Mermaid or diagram link]

## Environments

| Environment | URL | Purpose | Notes |
|-------------|-----|---------|-------|
| Production | [URL] | Live traffic | [Notes] |
| Staging | [URL] | Pre-prod testing | [Notes] |
| Development | [URL] | Dev testing | [Notes] |

## Infrastructure

| Component | Technology | Notes |
|-----------|------------|-------|
| [Component] | [Tech] | [Notes] |
```

---

## Common Pitfalls

| Pitfall | Why it's bad | What to do instead |
|---------|-------------|-------------------|
| Only Context diagram, no Container | L2 and Devs can't see internal structure | Always include at least Context + Container |
| Diagrams in proprietary tools only | Not everyone has the license | Use Mermaid or PlantUML (text-based) |
| No runtime/sequence diagrams | Key flows are hard to understand | Add sequence diagrams for the top 3-5 scenarios |
| arc42 sections left empty | Incomplete architecture documentation | Fill all 12 sections, even if briefly |
| No deployment view | L2 doesn't know how the system is deployed | Always include a deployment diagram |
| ADRs not linked from arc42 section 9 | Decisions are orphaned | Link all ADRs from the Architecture Decisions section |
| Diagrams out of date | Misleading readers | Add "Last reviewed: YYYY-MM-DD" and review quarterly |

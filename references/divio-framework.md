# Divio Framework — Deep Dive

The Divio framework structures documentation into four types, each serving a different purpose and audience. This document covers each type with examples tailored to Dev, L2 Operations, and L1 Support audiences.

## The Four Documentation Types

```
+-------------------+-------------------+
|   TUTORIALS       |   HOW-TO GUIDES   |
|   (Learning)      |   (Practical)     |
|   "How do I       |   "How do I       |
|    learn this?"   |    do X?"         |
+-------------------+-------------------+
|   REFERENCE       |   EXPLANATION     |
|   (Information)   |   (Understanding) |
|   "What is the    |   "Why does this  |
|    spec?"         |    work this way?"|
+-------------------+-------------------+
```

| Type | Question | Orientation | Style |
|------|----------|-------------|-------|
| Tutorial | "How do I learn this?" | Learning | Step-by-step, beginner, hand-holding |
| How-To Guide | "How do I do X?" | Task | Practical, goal-focused, steps to achieve a result |
| Reference | "What is the spec?" | Information | Precise, complete, no fluff, list-like |
| Explanation | "Why does this work this way?" | Understanding | Discursive, context, alternatives, history |

---

## 1. Tutorials

### Purpose

Tutorials are for **beginners** who know nothing about the system. They hold the reader's hand through a guided exercise that results in a small but meaningful achievement.

### Key Characteristics

- **Learning-oriented:** The goal is to teach, not to accomplish a real task.
- **Step-by-step:** Every step is explicit. No "you know how to do X" assumptions.
- **Beginner-safe:** The reader should never get stuck or confused.
- **Meaningful result:** The tutorial ends with something working (a running service, a passing test, a deployed feature).
- **Forgiving:** If the reader makes a mistake, the tutorial explains how to recover.

### What Tutorials Are NOT

- NOT a how-to guide (tutorials teach concepts; how-to guides accomplish tasks)
- NOT a reference (tutorials are narrative; reference is list-like)
- NOT an explanation (tutorials are practical; explanation is theoretical)

### Example: Dev Onboarding Tutorial

```markdown
# Onboarding: Make Your First Contribution to Order Service

This tutorial walks you through setting up the Order Service locally,
making a small change, and opening a pull request. By the end, you will
have made your first contribution to the squad.

## Prerequisites

- Git installed (check: `git --version`)
- .NET 8 SDK installed (check: `dotnet --version`)
- Docker Desktop running
- Access to the organization's GitHub

## Step 1: Clone the Repository

Open a terminal and run:

    git clone https://github.com/org/order-service.git
    cd order-service

## Step 2: Start the Dependencies

The service needs PostgreSQL and Kafka. Start them with:

    docker compose up -d

Verify they are running:

    docker compose ps

You should see `order-service-postgres` and `order-service-kafka` with
status "Up".

## Step 3: Run the Service

    dotnet run --project src/OrderService.API

Open http://localhost:5000/swagger in your browser. You should see the
Swagger UI with the Order API endpoints.

## Step 4: Make a Small Change

Open `src/OrderService.API/Controllers/OrdersController.cs` and find the
`GetAll` method. Add a comment above it:

    // Returns all orders with pagination support

## Step 5: Run the Tests

    dotnet test

All tests should pass.

## Step 6: Open a Pull Request

    git checkout -b tutorial/my-first-contribution
    git add .
    git commit -m "docs: add comment to GetAll endpoint"
    git push origin tutorial/my-first-contribution

Open a PR on GitHub. Tag your squad lead for review.

## Congratulations!

You have set up the service, made a change, tested it, and opened a PR.
Welcome to the squad!
```

### Example: L2 Operations Tutorial (CI/CD Pipeline)

```markdown
# Onboarding: Trigger Your First Deployment

This tutorial walks you through deploying the Order Service to staging
using the CI/CD pipeline.

## Step 1: Navigate to the Pipeline

Open GitHub Actions: https://github.com/org/order-service/actions
Select the "Deploy to Staging" workflow.

## Step 2: Trigger the Workflow

Click "Run workflow" → select branch `main` → click "Run workflow".

## Step 3: Monitor the Pipeline

Click the running workflow. Watch each step:
- Build → should pass in ~2 min
- Test → should pass in ~3 min
- Deploy → should complete in ~1 min

## Step 4: Verify the Deployment

Open https://staging-api.example.com/orders/health
You should see: `{"status": "healthy"}`

## Congratulations!

You have deployed the Order Service to staging.
```

---

## 2. How-To Guides

### Purpose

How-to guides are for **practitioners** who know the basics and need to accomplish a specific task. They are goal-oriented and practical.

### Key Characteristics

- **Task-oriented:** The guide has a clear goal (e.g., "How to purge a DLQ").
- **Practical:** Steps are actionable and lead to the desired outcome.
- **Assumes knowledge:** The reader knows the basics (unlike tutorials).
- **Copy-paste ready:** Commands are complete — no placeholders.
- **Focused:** One task per guide. Don't combine multiple goals.

### What How-To Guides Are NOT

- NOT a tutorial (how-to guides assume knowledge; tutorials teach from zero)
- NOT a reference (how-to guides are steps; reference is a complete spec)
- NOT an explanation (how-to guides are practical; explanation is theoretical)

### Example: L1 Support How-To Guide (Runbook)

```markdown
# How to Purge a Dead Letter Queue (DLQ)

## When to Use This Guide

Use this when the DLQ for the Order Service exceeds 1000 messages and
is causing Kafka consumer lag.

## Steps

### 1. Identify the DLQ Topic

    kafka-topics --bootstrap-server kafka-broker:9092 --list | grep DLQ

Expected output: `order-service.DLQ`

### 2. Check the Current DLQ Depth

    kafka-console-consumer --bootstrap-server kafka-broker:9092 \
      --topic order-service.DLQ --from-beginning --max-messages 0 \
      --property print.partition=true --property partition.offsets=true

### 3. Purge the DLQ

    kafka-topics --bootstrap-server kafka-broker:9092 \
      --alter --topic order-service.DLQ \
      --config retention.ms=1000

Wait 60 seconds for retention to take effect.

### 4. Reset Retention to Default

    kafka-topics --bootstrap-server kafka-broker:9092 \
      --alter --topic order-service.DLQ \
      --config retention.ms=604800000

### 5. Verify the DLQ is Empty

    kafka-console-consumer --bootstrap-server kafka-broker:9092 \
      --topic order-service.DLQ --from-beginning --max-messages 1

If you see no output, the DLQ is empty.

## Verification

- Kafka consumer lag should drop to 0 (check Grafana dashboard)
- Order Service health endpoint: https://api.example.com/orders/health

## Escalation

If the DLQ refills immediately after purging, escalate to L2 (Operations)
— there may be a poison message causing repeated failures.
```

### Example: L2 Operations How-To Guide (DB Migration)

```markdown
# How to Apply a Database Migration to Production

## Prerequisites

- Access to production database (via bastion host)
- Migration script reviewed and approved
- Operational window: Sundays 02:00-04:00 UTC

## Steps

### 1. Connect to the Production Database

    ssh bastion.prod
    psql -h prod-db.internal -U order_service -d order_service_prod

### 2. Create a Backup

    pg_dump order_service_prod > /backups/pre-migration-$(date +%Y%m%d).sql

### 3. Apply the Migration

    \i /migrations/2026-08-15-add-shipment-column.sql

### 4. Verify the Migration

    \d orders

You should see the new `shipment_id` column.

### 5. Run the Rollback if Needed

If anything looks wrong:

    \i /migrations/rollback/2026-08-15-rollback-add-shipment-column.sql

### 6. Notify the Team

Post in #ops-channel: "Migration 2026-08-15 applied successfully."

## Verification

- API health check: https://api.example.com/orders/health
- Run smoke tests: ./scripts/run-tests.ps1 -Stage Smoke
```

---

## 3. Reference

### Purpose

Reference documentation is the **complete, precise specification** of the system. It is information-oriented — the reader looks something up, not learns something.

### Key Characteristics

- **Information-oriented:** The goal is to provide facts, not to teach.
- **Precise and complete:** Nothing is omitted. Every env var, every API endpoint, every config option.
- **List-like:** Organized for quick lookup (tables, lists, alphabetized).
- **No narrative:** No story, no steps, no hand-holding.
- **Agnostic to the reader:** Works for any audience (Dev, L2, L1) — it's just facts.

### What Reference Is NOT

- NOT a tutorial (reference doesn't teach; it informs)
- NOT a how-to guide (reference doesn't have steps; it has specs)
- NOT an explanation (reference doesn't discuss why; it states what)

### Example: Environment Variables Reference

```markdown
# Environment Variables

| Name | Description | Default | Impact of Change | Required |
|------|-------------|---------|------------------|----------|
| `DATABASE_URL` | Primary PostgreSQL connection string | — | Service cannot start without it | Yes |
| `DATABASE_POOL_SIZE` | Max connections in the pool | `20` | Increasing improves throughput; decreasing saves resources | No |
| `REDIS_URL` | Redis cache connection string | `localhost:6379` | Cache disabled if unset; performance degrades | No |
| `KAFKA_BOOTSTRAP_SERVERS` | Kafka broker addresses | `localhost:9092` | Service cannot process events without it | Yes |
| `JWT_SECRET` | Secret key for JWT signing | — | Changing it invalidates all existing tokens | Yes |
| `LOG_LEVEL` | Logging verbosity | `Information` | `Debug` increases volume; `Warning` reduces detail | No |
| `FEATURE_NEW_BILLING` | Enable new billing engine | `false` | Enables v2 billing logic; requires DB migration v3 | No |
| `RATE_LIMIT_MAX_REQUESTS` | Max requests per window | `100` | Lowering protects the service; raising allows more traffic | No |
| `RATE_LIMIT_WINDOW_SECONDS` | Rate limit window duration | `60` | Adjust with `RATE_LIMIT_MAX_REQUESTS` | No |
```

### Example: API Endpoints Reference

```markdown
# API Endpoints

| Method | Path | Description | Auth | Rate Limited |
|--------|------|-------------|------|--------------|
| GET | `/api/v1/orders` | List orders with pagination | JWT / API Key | Yes (100/60s) |
| GET | `/api/v1/orders/{id}` | Get a single order | JWT / API Key | Yes (100/60s) |
| POST | `/api/v1/orders` | Create a new order | JWT (Admin) | Yes (20/60s) |
| PUT | `/api/v1/orders/{id}` | Update an order | JWT (Admin) | Yes (20/60s) |
| DELETE | `/api/v1/orders/{id}` | Delete an order | JWT (Admin) | Yes (5/60s) |
| GET | `/health` | Health check | None | No |
| GET | `/swagger/v1/swagger.json` | OpenAPI spec | None | No |
```

---

## 4. Explanation

### Purpose

Explanation documents provide **context and understanding**. They discuss why things are the way they are, alternatives considered, and historical decisions.

### Key Characteristics

- **Understanding-oriented:** The goal is to deepen the reader's mental model.
- **Discursive:** No strict format. Can include narrative, comparisons, history.
- **Context-rich:** Discusses alternatives, trade-offs, constraints.
- **Not action-oriented:** The reader is not expected to do anything after reading.
- **Opinion-aware:** Can include the author's perspective and reasoning.

### What Explanation Is NOT

- NOT a tutorial (explanation doesn't teach a skill)
- NOT a how-to guide (explanation doesn't have steps)
- NOT a reference (explanation doesn't list specs)

### Example: Architecture Explanation

```markdown
# Why We Chose Event-Driven Architecture for Order Processing

## Context

When the Order Service was first designed in 2025, we considered two
approaches for order processing:

1. **Synchronous (REST):** Order Service calls Payment Service and
   Inventory Service directly via HTTP.
2. **Event-Driven (Kafka):** Order Service publishes an `OrderCreated`
   event. Payment and Inventory services consume it asynchronously.

## Why We Chose Event-Driven

### Decoupling

With synchronous calls, if Payment Service is down, Order Service fails
to create orders. With events, Order Service publishes and moves on —
Payment Service processes the event when it recovers.

### Scalability

Synchronous calls create a chain of dependencies. Under load, the entire
chain must scale together. With events, each consumer scales independently.

### Auditability

Events are stored in Kafka and can be replayed. This gives us a complete
audit trail of every order event, which is critical for financial
compliance.

## Trade-offs

### Eventual Consistency

The trade-off is that order confirmation is not immediate. The customer
sees "Order received, processing..." instead of "Order confirmed." We
mitigated this with a status polling endpoint and WebSocket notifications.

### Operational Complexity

Kafka adds operational overhead (cluster management, consumer group
monitoring, DLQ handling). This is documented in the L1 Support runbooks.

### Debugging

Tracing a request across services is harder with events. We use
correlation IDs propagated in event headers and distributed tracing
(OpenTelemetry) to mitigate this.

## Alternatives We Rejected

### Synchronous with Circuit Breaker

We considered synchronous calls with a circuit breaker pattern. This
would have been simpler but still coupled availability across services.
The circuit breaker would degrade the customer experience during outages.

### Hybrid (Sync for Critical, Async for Non-Critical)

We considered sync for payment (critical) and async for inventory
(non-critical). This was rejected because it created two code paths and
increased complexity without proportional benefit.

## Related ADRs

- [ADR-003: Use Kafka as the event broker](../adrs/ADR-003-use-kafka.md)
- [ADR-007: Use correlation IDs for distributed tracing](../adrs/ADR-007-correlation-ids.md)
```

---

## Divio x Audience Matrix

| Divio Type | Dev | L2 Operations | L1 Support |
|------------|-----|---------------|------------|
| **Tutorial** | Onboarding: "Make your first contribution" | Onboarding: "Trigger your first deployment" | Onboarding: "Respond to your first alert" |
| **How-To** | "How to add a new endpoint" | "How to apply a DB migration" | "How to purge a DLQ" |
| **Reference** | API contracts, env vars, data model | Env config, pipeline triggers, deployment topology | Alert catalog, escalation matrix, runbook index |
| **Explanation** | "Why we chose event-driven architecture" | "Why deployments use blue-green strategy" | "Why the DLQ exists and how it prevents data loss" |

---

## Common Mistakes

| Mistake | Why it's wrong | What to do instead |
|---------|---------------|-------------------|
| Mixing tutorial and how-to | Confuses beginners with assumed knowledge | Keep tutorials for beginners; how-to for practitioners |
| Writing reference as prose | Hard to scan for a specific fact | Use tables, lists, and alphabetical ordering |
| Explanation with steps | Turns understanding into a task | Remove steps; focus on why, not how |
| How-to guide with too much theory | Slows down the practitioner | Move theory to Explanation; keep how-to practical |
| No tutorials at all | New joiners struggle to onboard | Always have at least one onboarding tutorial |
| Reference that's incomplete | Reader can't trust it and looks elsewhere | Be exhaustive — list every env var, every endpoint |

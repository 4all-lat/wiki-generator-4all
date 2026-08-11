# ADR Format — Deep Dive

Architecture Decision Records (ADRs) capture design choices made during software development. This document covers the ADR structure, lifecycle, numbering, and storage conventions.

## What is an ADR?

An ADR is a short text document that captures a single architectural decision. It records the context, the decision, and the consequences. ADRs are stored alongside the code and version-controlled.

### Why ADRs?

- **Traceability:** Future developers can understand why a decision was made.
- **Accountability:** Decisions are explicit, not implicit.
- **Onboarding:** New team members can read the history of decisions.
- **Avoiding re-litigation:** Once a decision is accepted, the team moves on. If someone wants to revisit it, they create a new ADR that supersedes the old one.

---

## ADR Structure

Every ADR must include the following fields:

### Mandatory Fields

| Field | Description |
|------|-------------|
| **Title** | Short, descriptive name. Format: `ADR-NNN: short-title-in-kebab-case` |
| **Date** | YYYY-MM-DD — when the decision was made |
| **Status** | Proposed / Accepted / Deprecated / Superseded |
| **Context** | The forces, constraints, and alternatives that led to this decision |
| **Decision** | What was decided — clear and unambiguous |
| **Consequences** | The impact of the decision (positive, negative, neutral) |

### Optional Fields

| Field | Description |
|------|-------------|
| **Decision Drivers** | Key factors that influenced the decision |
| **Considered Options** | Alternatives that were evaluated |
| **Pros and Cons** | Per-option analysis |
| **Related ADRs** | Links to related or superseded ADRs |
| **Tags** | For categorization (e.g., `database`, `security`, `messaging`) |
| **Authors** | Who authored the ADR |
| **Reviewers** | Who reviewed/approved the ADR |

---

## ADR Lifecycle

```
                    +------------+
                    |  Proposed  |
                    +------------+
                         |
                    [Reviewed by
                     Architecture Council]
                         |
                         v
                    +------------+
                    |  Accepted  |
                    +------------+
                         |
                    [New ADR supersedes
                     or decision is no longer relevant]
                         |
                    +------+------+
                    |             |
                    v             v
              +-----------+ +-------------+
              | Deprecated| | Superseded  |
              +-----------+ | by ADR-NNN  |
                            +-------------+
```

### Status Definitions

| Status | Meaning |
|--------|---------|
| **Proposed** | The ADR has been written but not yet reviewed/approved. It is a draft. |
| **Accepted** | The ADR has been reviewed and approved. The decision is in effect. |
| **Deprecated** | The decision is no longer relevant or has been reversed. The ADR remains for historical reference. |
| **Superseded** | The decision has been replaced by a newer ADR. The ADR links to the superseding ADR. |

### Status Transition Rules

- `Proposed` → `Accepted`: After review and approval by the Architecture Council (or squad lead for local decisions).
- `Accepted` → `Deprecated`: When the decision is no longer relevant. No new ADR replaces it.
- `Accepted` → `Superseded by ADR-NNN`: When a new ADR replaces this decision. The old ADR links to the new one.
- `Deprecated` and `Superseded` are terminal states — they cannot transition back.

---

## Numbering Convention

- ADRs are numbered sequentially: `ADR-001`, `ADR-002`, `ADR-003`, ...
- Numbers are never reused, even if an ADR is deprecated or superseded.
- The number is assigned when the ADR is created (status `Proposed`).
- File name format: `ADR-NNN-short-title-in-kebab-case.md`

**Examples:**
```
ADR-001-use-postgresql-for-event-store.md
ADR-002-use-kafka-as-message-broker.md
ADR-003-implement-saga-pattern-for-distributed-transactions.md
ADR-004-use-opentelemetry-for-distributed-tracing.md
```

---

## Storage Convention

ADRs are stored in the Spoke's `02-Architecture` section:

```
docs/02-architecture/
  adrs/
    ADR-001-use-postgresql-for-event-store.md
    ADR-002-use-kafka-as-message-broker.md
    ADR-003-implement-saga-pattern-for-distributed-transactions.md
    ADR-004-use-opentelemetry-for-distributed-tracing.md
```

### ADR Index

Maintain an index in `docs/02-architecture/adrs/README.md`:

```markdown
# Architecture Decision Records

| # | Title | Status | Date | Superseded By |
|---|-------|--------|------|---------------|
| 001 | Use PostgreSQL for event store | Accepted | 2026-01-15 | — |
| 002 | Use Kafka as message broker | Accepted | 2026-01-20 | — |
| 003 | Implement Saga pattern for distributed transactions | Superseded | 2026-02-01 | ADR-007 |
| 004 | Use OpenTelemetry for distributed tracing | Accepted | 2026-02-10 | — |
| 005 | Use Redis for distributed caching | Deprecated | 2026-03-01 | — |
| 006 | Adopt CQRS for order queries | Accepted | 2026-03-15 | — |
| 007 | Replace Saga with Outbox pattern | Accepted | 2026-04-01 | — |
```

---

## ADR Promotion to Hub

ADRs that affect global standards (not just one service) are promoted to the Hub's `01-Architecture-Guidelines`:

### Promotion Process

1. **Spoke creates ADR** with status `Proposed`.
2. **Architecture Council reviews** the ADR.
3. **If accepted as a global standard:**
   - Copy the ADR to `Hub/01-Architecture-Guidelines/adrs/` with the same number.
   - Update the Spoke ADR's status to `Accepted` and add: `Promoted to Hub: [ADR-NNN]`.
4. **If rejected as a global standard but valid locally:**
   - The Spoke ADR remains `Accepted` locally.
   - No promotion to Hub.

### What Qualifies for Promotion?

| Decision Type | Promote to Hub? |
|---------------|-----------------|
| Use PostgreSQL for event store (specific to one service) | No — local Spoke ADR |
| Standardize on Kafka as the org-wide message broker | Yes — promote to Hub |
| Use Saga pattern for this service's transactions | No — local Spoke ADR |
| All services must use OpenTelemetry for tracing | Yes — promote to Hub |
| Use Redis for caching in this service | No — local Spoke ADR |
| All APIs must use API Key auth with `X-API-Key` header | Yes — promote to Hub |

---

## Example ADR

```markdown
# ADR-007: Replace Saga Pattern with Outbox Pattern

**Date:** 2026-04-01
**Status:** Accepted
**Authors:** jane.doe@example.com
**Reviewers:** Architecture Council
**Tags:** messaging, transactions, reliability
**Supersedes:** ADR-003

## Context

ADR-003 introduced the Saga pattern for distributed transactions across
the Order, Payment, and Inventory services. After 6 months in production,
we identified the following issues:

1. **Compensating transactions are complex:** Each service must implement
   a compensating action for every step. This has led to 3 production
   incidents where compensation failed.
2. **No atomicity guarantee:** If the Saga coordinator crashes mid-Saga,
   the system is left in an inconsistent state. We added a Saga state
   store, but this adds complexity.
3. **Hard to test:** End-to-end Saga tests are slow and flaky because
   they require all services to be running.

### Decision Drivers

- Reliability: we need guaranteed atomicity for order creation + payment
- Simplicity: the team spends too much time on compensation logic
- Testability: we need tests that are fast and reliable

### Considered Options

#### Option 1: Keep Saga, add better tooling

**Pros:**
- No architectural change
- Saga is a well-known pattern

**Cons:**
- Does not solve the atomicity problem
- Still requires compensating transactions
- Tooling adds complexity without solving the root cause

#### Option 2: Outbox Pattern

**Pros:**
- Atomicity: the outbox table is in the same transaction as the order
  insert, guaranteeing atomic write
- Simplicity: no compensating transactions needed
- Reliability: a relay worker reads the outbox table and publishes to
  Kafka, with at-least-once delivery
- Testability: the outbox can be tested with unit tests (no Kafka needed)

**Cons:**
- Requires a new table (`outbox_events`) in the Order Service database
- The relay worker is a new component to monitor
- Messages may be duplicated (requires idempotent consumers)

#### Option 3: Two-Phase Commit (2PC)

**Pros:**
- True atomicity across services

**Cons:**
- 2PC is blocking and slow
- Not supported by Kafka
- Anti-pattern for microservices

## Decision

We will adopt the **Outbox Pattern** (Option 2).

The Order Service will write to an `outbox_events` table in the same
database transaction as the order insert. A relay worker (using Debezium
CDC or a polling approach) will read the outbox table and publish events
to Kafka.

Consumers must be made idempotent by checking event IDs before processing.

## Consequences

### Positive

- **Atomicity guaranteed:** Order creation and event publishing are
  atomic. No more inconsistent state.
- **Simpler code:** No compensating transactions to implement or test.
- **Better testability:** Outbox logic can be unit-tested without Kafka.
- **Reliability:** At-least-once delivery with idempotent consumers
  guarantees no lost events.

### Negative

- **New table:** `outbox_events` adds storage and requires maintenance.
- **New component:** The relay worker must be monitored and scaled.
- **Duplicate events:** Consumers must implement idempotency checks,
  adding complexity to consumer code.
- **Migration effort:** Existing Saga code must be removed and replaced
  with outbox logic. Estimated 2 sprints.

### Neutral

- **Debezium vs. polling:** We will start with polling for simplicity
  and evaluate Debezium if throughput becomes an issue.

## Related ADRs

- **Supersedes:** [ADR-003: Implement Saga pattern](ADR-003-implement-saga-pattern.md)
- **Related:** [ADR-002: Use Kafka as message broker](ADR-002-use-kafka-as-message-broker.md)
```

---

## Common Pitfalls

| Pitfall | Why it's bad | What to do instead |
|---------|-------------|-------------------|
| No Consequences field | Decision rationale is incomplete | Always fill consequences (positive + negative) |
| ADR too long | Nobody reads it | Keep it to 1-2 pages. Link to external docs for detail. |
| No alternatives considered | Looks like the decision was arbitrary | Always list at least 2-3 considered options |
| Status never updated | Stale ADRs are misleading | Update status when decisions change |
| ADRs not version-controlled | History is lost | Store ADRs in Git alongside the code |
| No ADR index | Hard to find relevant ADRs | Maintain an index table in `adrs/README.md` |
| Numbers reused | Confusing references | Numbers are permanent — never reuse |
| ADRs for trivial decisions | Noise in the ADR log | Only record decisions with lasting architectural impact |

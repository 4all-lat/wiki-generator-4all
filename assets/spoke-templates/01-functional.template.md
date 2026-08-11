# Functional Documentation — [SERVICE NAME]

> **Spoke Level — Section 01 (Functional)**
> **Divio Category:** Explanation
> **Primary Audience:** Dev, L2 Operations

Last reviewed: YYYY-MM-DD

---

## 1. Business Rules

### Rule 1: [Rule Name]

**Description:** [What the rule is and why it exists.]

**Implementation:** [Where in the code this rule is enforced — file/method reference.]

**Edge cases:** [Exceptions or special cases.]

### Rule 2: [Rule Name]

[Repeat for each business rule.]

---

## 2. Use Cases

### Use Case 1: [Name]

| Field | Value |
|-------|-------|
| **Actor** | [Who initiates: Customer, Admin, System] |
| **Trigger** | [What starts the use case] |
| **Preconditions** | [What must be true before starting] |
| **Happy Path** | 1. [Step 1] 2. [Step 2] 3. [Step 3] |
| **Alternative Paths** | [What can go differently] |
| **Postconditions** | [What is true after completion] |
| **Error Scenarios** | [What can fail and how it's handled] |

### Use Case 2: [Name]

[Repeat for each use case.]

---

## 3. Domain Model

### Entities

| Entity | Description | Key Attributes |
|--------|-------------|---------------|
| [Entity 1] | [Description] | [id, name, createdAt, ...] |
| [Entity 2] | [Description] | [id, email, role, ...] |

### Value Objects

| Value Object | Description | Attributes |
|--------------|-------------|------------|
| [VO 1] | [Description] | [amount, currency] |
| [VO 2] | [Description] | [street, city, zipCode] |

### Aggregates

| Aggregate Root | Contains | Invariants |
|----------------|----------|------------|
| [Root 1] | [Entity 1, VO 1] | [Invariant: total must be > 0] |
| [Root 2] | [Entity 2, VO 2] | [Invariant: email must be unique] |

### Domain Events

| Event | Trigger | Payload | Consumers |
|-------|---------|---------|-----------|
| [Event 1] | [When it's published] | [Fields] | [Which services consume it] |
| [Event 2] | [When it's published] | [Fields] | [Which services consume it] |

---

## 4. Business Process Flows

### Flow 1: [Name]

```
[Step 1] → [Step 2] → [Decision] → [Step 3a] or [Step 3b]
```

> Use Mermaid for visual flow diagrams.

```mermaid
graph LR
    A[Start] --> B{Condition}
    B -->|Yes| C[Step 3a]
    B -->|No| D[Step 3b]
    C --> E[End]
    D --> E
```

---

## 5. Glossary

| Term | Definition |
|------|------------|
| [Term 1] | [Definition] |
| [Term 2] | [Definition] |
| [Term 3] | [Definition] |

---
name: wiki-generator-4all
description: Platform-agnostic Hub & Spoke documentation standard for global project management. Integrates arc42, C4 Model, ADRs, and Divio's framework, focusing on Dev, L2 Operations, and L1 Support (24x7). Use when setting up project documentation, creating repo wikis, writing runbooks, generating ADRs, or auditing doc compliance.
---

# Wiki Generator 4All — Hub & Spoke Documentation Standard

A platform-agnostic documentation standard for global project management. Applies the Hub & Spoke model to separate centralized governance (Hub) from distributed, repo-level details (Spoke). Integrates arc42, C4 Model, ADRs, and Divio's documentation framework. Designed for agile squads and modern architectures (microservices, event-driven).

## When to Use This Skill

- Setting up documentation for a new project or repository
- Creating a global project wiki (Hub) or repo-level docs (Spoke)
- Writing L2 Operations or L1 Support (24x7) documentation
- Creating ADRs, runbooks, or architecture docs (C4 / arc42)
- Auditing documentation compliance against the Hub & Spoke standard
- Adapting documentation structure to Git, Confluence, or Notion
- Onboarding a new squad into an existing documentation ecosystem
- Responding to "how should we document this service?" questions

---

## 1. The Hub & Spoke Model

Documentation is split into two levels: **Hub** (global governance) and **Spoke** (repo-level implementation). The Hub owns standards and templates; Spokes own the actual content for each service.

```
                    HUB (Global Project Wiki)
                   +---------------------------+
                   |  00-Vision-Strategy       |
                   |  01-Architecture-Guidelines|
                   |  02-Service-Catalog       |
                   |  03-Official-Templates    |
                   +---------------------------+
                          /    |    \
                        /      |      \
                      /        |        \
                    /          |          \
    SPOKE A      SPOKE B      SPOKE C      SPOKE D
  /docs          /docs        /docs        /docs
  Service A      Service B    Service C    Service D
```

### Hub Level (Global Project Wiki)

Lives at the global organization level. Focuses on cross-cutting governance.

| Section | Content | Owner |
|---------|---------|-------|
| `00-Vision-Strategy` | Tech roadmap, team topologies, overarching principles | Architecture Council |
| `01-Architecture-Guidelines` | Approved design patterns, integration standards (API First, Event-Driven), Tech Radar | Architecture Council |
| `02-Service-Catalog` | Live inventory of repositories, APIs, and Squad Ownership | Platform Team |
| `03-Official-Templates` | Master templates for the Spoke model | Documentation Guild |

### Spoke Level (Repository / Squad Environment)

Lives alongside the code (e.g., `/docs` folder). Critical for Devs, L2 (Operations/Consulting), and L1 (24x7 Support).

| Section | Content | Primary Audience |
|---------|---------|-----------------|
| `00-Home` | README: purpose, stack, quickstart. Divio Tutorials for onboarding | Dev (new joiners) |
| `01-Functional` | Business rules, use cases, domain logic | Dev, L2 |
| `02-Architecture` | C4 Model diagrams, arc42 sections, ADRs | Dev, L2 |
| `03-Technical` | API Contracts (OpenAPI/AsyncAPI), env vars reference, explanations | Dev, L2 |
| `04-Security` | RBAC matrices, secrets management, compliance | Dev, L2, Security |
| `05-Quality` | Test strategy, coverage goals, static analysis rules | Dev, QA |
| `06-L2-Operations` | Deployments, advanced configs, DB migrations | L2 Operations |
| `07-L1-Support` | 24x7 operational survival guides, runbooks | L1 Support |
| `CHANGELOG.md` | Keep a Changelog format, Conventional Commits mapping | Dev, L2 |

### Governance Rules

- **Hub owns templates & standards.** Spokes must not redefine structure — only fill in content.
- **Spokes own implementation details.** The Hub never contains service-specific operational procedures.
- **Spokes reference Hub templates.** Each Spoke's `00-Home` links back to the Hub's `03-Official-Templates`.
- **Hub catalog auto-updates.** The `02-Service-Catalog` is populated from Spoke metadata (repo URL, squad, API endpoints, status).
- **ADR cross-referencing.** Spoke ADRs that affect global standards are promoted to Hub `01-Architecture-Guidelines`.

See `references/hub-and-spoke-model.md` for the full governance model.

---

## 2. Audience Matrix

Cross-reference of Spoke sections, target audiences, and Divio documentation categories.

| Section | Dev | L2 Ops | L1 Support | Divio Category |
|---------|-----|--------|------------|----------------|
| `00-Home` | Primary | Secondary | Secondary | Tutorial |
| `01-Functional` | Primary | Primary | Reference | Explanation |
| `02-Architecture` | Primary | Primary | Reference | Explanation |
| `03-Technical` | Primary | Primary | Reference | Reference |
| `04-Security` | Primary | Primary | Reference | Reference |
| `05-Quality` | Primary | — | — | How-To Guide |
| `06-L2-Operations` | Secondary | Primary | Reference | How-To Guide |
| `07-L1-Support` | — | Secondary | Primary | How-To Guide |
| `CHANGELOG.md` | Primary | Primary | Reference | Reference |

### Audience Definitions

- **Dev (Developer):** Writes and maintains code. Needs onboarding, architecture context, API contracts, and test strategy.
- **L2 Operations:** Performs advanced configurations, deployments, and structural interventions. Needs deployment guides, DB migration procedures, env config, and changelogs.
- **L1 Support (24x7):** Ensures system survival at 3:00 AM. Needs runbooks, alert mappings, troubleshooting decision trees, and escalation matrices. Must be direct and unambiguous — no deep context required.

See `references/divio-framework.md` for the full Divio framework deep dive.

---

## 3. Documentation Standards

### arc42 (12 Sections)

1. Introduction and Goals
2. Constraints
3. Context and Scope
4. Solution Strategy
5. Building Block View
6. Runtime View
7. Deployment View
8. Cross-cutting Concepts
9. Architecture Decisions (links to ADRs)
10. Quality Requirements
11. Risks and Technical Debt
12. Glossary

### C4 Model (4 Levels)

| Level | Audience | What it shows |
|-------|----------|---------------|
| Context | All (business + tech) | System in its environment, external dependencies |
| Container | Dev, L2 | High-level technical components (apps, databases, message brokers) |
| Component | Dev | Internal structure of a container (classes, modules, interfaces) |
| Code | Dev (optional) | Detailed class/package diagrams (usually auto-generated) |

Recommended diagram tools: Structurizr, PlantUML, Mermaid, Excalidraw (for hand-drawn style).

See `references/c4-and-arc42.md` for the full C4 + arc42 integration guide.

### ADRs (Architecture Decision Records)

**Mandatory fields:**
- **Title:** Short, descriptive
- **Date:** YYYY-MM-DD
- **Status:** Proposed | Accepted | Deprecated | Superseded
- **Context:** Why this decision is needed (forces, constraints, alternatives)
- **Decision:** What was decided
- **Consequences:** Impact (positive, negative, neutral)

**Lifecycle:**
```
Proposed → Accepted → (Deprecated | Superseded by ADR-NNN)
```

**Storage:** `docs/02-architecture/adrs/ADR-NNN-short-title.md`

See `references/adr-format.md` for the full ADR format and lifecycle guide.

### Divio Framework (4 Documentation Types)

| Type | Question it answers | Style |
|------|---------------------|-------|
| Tutorial | "How do I learn this?" | Learning-oriented, step-by-step, beginner |
| How-To Guide | "How do I do X?" | Task-oriented, practical, goal-focused |
| Reference | "What is the spec?" | Information-oriented, precise, complete |
| Explanation | "Why does this work this way?" | Understanding-oriented, discursive, context |

See `references/divio-framework.md` for the full framework with examples per audience.

### Keep a Changelog & Conventional Commits

- **Changelog format:** `Keep a Changelog` — Added, Changed, Deprecated, Removed, Fixed, Security sections.
- **Commits:** `Conventional Commits` — `feat:`, `fix:`, `docs:`, `refactor:`, `BREAKING CHANGE:`.
- **PR traceability:** Each changelog entry maps to a PR number and commit type.

See `references/changelog-and-commits.md` for the full format and mapping rules.

---

## 4. Spoke Level — Mandatory Structure

Each repository must have a `/docs` folder with the following mandatory sections. Missing sections fail compliance validation.

### 00-Home (README.md)

- **Purpose:** What this service does in 2-3 sentences.
- **Stack:** Language, framework, database, message broker.
- **Quickstart:** How to run locally in < 5 minutes.
- **Onboarding (Divio Tutorial):** Step-by-step guide for a new developer to make their first contribution.
- **Links:** Hub Service Catalog entry, architecture diagrams, API docs.

### 01-Functional

- **Business Rules:** Domain logic, invariants, calculations.
- **Use Cases:** Key user journeys and system responses.
- **Domain Model:** Entities, value objects, aggregates (DDD context if applicable).
- **Glossary:** Domain-specific terms used in this service.

### 02-Architecture

- **C4 Diagrams:**
  - Context diagram (system in its environment)
  - Container diagram (high-level technical components)
  - Component diagram (internal structure — optional for small services)
- **arc42 Sections:**
  - System scope and context
  - Solution strategy
  - Building block view
  - Runtime view (sequence diagrams for key flows)
  - Cross-cutting concepts (logging, error handling, auth)
- **ADRs:** All architecture decisions in `docs/02-architecture/adrs/`

### 03-Technical

- **API Contracts:** OpenAPI spec (REST) or AsyncAPI spec (event-driven). Link to live Swagger/Redoc if available.
- **Environment Variables (Divio Reference):** Complete table — Name, Description, Default, Impact of change.
- **Feature Flags:** Name, Description, Default, Impact.
- **Dependencies:** External services, libraries, and their versions.
- **Data Model:** ER diagram or schema description. Migration history link.

### 04-Security

- **RBAC Matrix:** Role x Permission table.
- **Secrets Management:** Where secrets live (vault, env vars, K8s secrets), rotation policy.
- **Compliance:** Applicable standards (GDPR, SOC2, PCI-DSS) and how this service complies.
- **Threat Model:** Key attack surfaces and mitigations (can link to STRIDE analysis).

### 05-Quality

- **Test Strategy:** Unit, Integration, E2E — what is tested at each level.
- **Coverage Goals:** Minimum coverage % per module type.
- **Static Analysis:** Linters, SAST tools, and their configurations.
- **CI Quality Gates:** What must pass before merge.

### 06-L2-Operations

- **Release & CI/CD Guides:** Pipeline triggers, manual execution steps, emergency bypass procedures.
- **Database & Schemas:** Migration procedures (SQL/NoSQL). **Mandatory:** operational windows, rollback scripts per migration, tuning notes (indexes, memory grants, CDC).
- **Environment Config:** Comprehensive tables for Env Vars and Feature Flags (Name, Description, Default, Impact).
- **Deployment Topology:** Infrastructure diagram, scaling rules, health checks.
- **Changelog & PRs:** Standardized release notes mapping PRs to features/fixes.

### 07-L1-Support (24x7)

Designed for system survival at 3:00 AM. **Must be direct and unambiguous.**

- **Runbooks:** Step-by-step mitigation guides (e.g., "How to purge a DLQ"). Copy-paste ready CLI commands. Divio How-To Guides.
- **Monitoring & Alerts:** Links to APM dashboards. For each alert:
  - Alert Name & Trigger Condition (e.g., "CPU > 85% for 5m")
  - Business Impact (What degrades/fails?)
  - Immediate Actions (Step-by-step stabilization)
- **Troubleshooting:** Decision trees for known failures and workarounds.
- **Escalation Matrix:** Clear SLAs and conditions for escalating to L2 (Operations) or L3 (Core Squad). Contact details.

### CHANGELOG.md

- Format: [Keep a Changelog](https://keepachangelog.com/)
- Versioning: [Semantic Versioning](https://semver.org/)
- Entries map to Conventional Commits and PR numbers.

---

## 5. Writing Guidelines: L2 Operations & Deployment

Assumes L2 teams perform advanced configurations, deployments, and structural interventions.

### Release & CI/CD Guides

- **Pipeline triggers:** What starts a deployment (push to main, manual trigger, scheduled).
- **Manual execution steps:** Exact commands or UI clicks for manual deploys.
- **Emergency bypass:** How to deploy a hotfix bypassing normal CI (with mandatory post-deploy follow-up).
- **Rollback procedure:** How to revert to the previous version, step-by-step.

### Database & Schemas

- **Migration procedures:** Exact steps for applying migrations (SQL/NoSQL).
- **Operational windows:** When migrations can be applied (e.g., "Sundays 02:00-04:00 UTC, low-traffic window").
- **Rollback scripts:** Every migration must have a tested rollback script.
- **Tuning notes:** Indexes to create/rebuild, memory grants, CDC configuration changes.
- **Data backfill:** Procedures for large data migrations (batch size, throttling, verification).

### Environment Configuration

Comprehensive tables for Env Vars and Feature Flags:

| Name | Description | Default | Impact of Change | Required |
|------|-------------|---------|------------------|----------|
| `DATABASE_URL` | Primary DB connection string | — | Service cannot start without it | Yes |
| `REDIS_URL` | Cache connection string | `localhost:6379` | Cache disabled if unset; performance degrades | No |
| `FEATURE_NEW_BILLING` | Enable new billing engine | `false` | Enables v2 billing logic; requires schema migration v3 | No |

### Changelog & PRs

- Every PR must update `CHANGELOG.md` under an `[Unreleased]` section.
- PR title follows Conventional Commits format.
- On release, `[Unreleased]` becomes `[VERSION] - YYYY-MM-DD`.

---

## 6. Writing Guidelines: L1 Support (24x7)

Designed for system survival at 3:00 AM. **Must be direct and unambiguous.** No deep architectural context — assume the reader has minimal system knowledge and high stress.

### Runbooks

- **Format:** Divio How-To Guide — task-oriented, practical, goal-focused.
- **Style:** Copy-paste ready. Every command must be complete — no placeholders like `<your-server>`.
- **Structure per runbook:**
  1. **Symptom:** What the operator sees (alert name, log error, user complaint).
  2. **Immediate Action:** First thing to do (always a safe, reversible action).
  3. **Step-by-Step:** Numbered steps with exact commands.
  4. **Verification:** How to confirm the issue is resolved.
  5. **Escalation:** When and who to escalate to if steps fail.

### Monitoring & Alerts

For each alert, document:

| Field | Example |
|-------|---------|
| **Alert Name** | `HighCPU-DispatchService` |
| **Trigger Condition** | CPU > 85% for 5 minutes |
| **Business Impact** | Dispatch API latency degrades; orders may time out |
| **Immediate Actions** | 1. Check `/metrics` endpoint. 2. Scale out: `kubectl scale deploy/dispatch --replicas=5`. 3. Check for runaway queries in DB dashboard. |
| **Dashboard Link** | [Grafana: Dispatch Service](https://grafana.example.com/d/dispatch) |
| **Escalate to L2 if** | CPU remains > 85% after scaling, or latency P95 > 10s for 10 min |

### Troubleshooting Decision Trees

Use simple if/then text trees (no complex flowcharts — must be readable in a terminal):

```
Symptom: Dispatch API returning 500 errors
├── Check health endpoint: GET /health
│   ├── 200 OK → API is up, check downstream
│   │   ├── Check DB connectivity: kubectl exec ... pg_isready
│   │   │   ├── OK → Check for blocking locks: SELECT * FROM pg_locks ...
│   │   │   └── FAIL → Escalate to L2 (DB team)
│   └── 503 → API is degraded
│       └── Check pod restarts: kubectl get pods -l app=dispatch
│           ├── CrashLoopBackOff → See runbook: "Pod CrashLoop"
│           └── Running → Check recent deployment: kubectl rollout history
└── Timeout → Check network policies and service mesh
```

### Escalation Matrix

| Severity | Response Time | Escalate To | Conditions |
|----------|---------------|-------------|------------|
| **SEV1** (Critical) | 5 min | L2 On-call + L3 Core Squad | Service down, data loss risk |
| **SEV2** (High) | 15 min | L2 On-call | Major feature degraded, no workaround |
| **SEV3** (Medium) | 1 hour | L2 On-call (business hours) | Minor feature degraded, workaround exists |
| **SEV4** (Low) | 1 business day | Squad via ticket | Cosmetic, non-impacting |

**Contact details:** Include phone numbers, PagerDuty schedule links, and Slack channels. Never put personal emails — use team aliases.

---

## 7. Platform Adaptation

The Hub & Spoke structure is platform-agnostic. Here is how to map it to common platforms.

### Git (Markdown Files)

| Hub & Spoke | Git Mapping |
|-------------|-------------|
| Hub | Dedicated repo `org-wiki` or `documentation-hub` |
| Spoke | `/docs` folder in each service repo |
| ADRs | `docs/02-architecture/adrs/ADR-NNN-title.md` |
| Templates | `org-wiki/03-official-templates/` |
| Service Catalog | `org-wiki/02-service-catalog/README.md` (or generated from metadata) |
| Diagrams | Mermaid (inline), PlantUML (`.puml` files), or Excalidraw (`.excalidraw` files) |

### Confluence (Space/Page Hierarchy)

| Hub & Spoke | Confluence Mapping |
|-------------|---------------------|
| Hub | Space: `ORG-WIKI` |
| `00-Vision-Strategy` | Page: `ORG-WIKI > 00 Vision & Strategy` |
| `01-Architecture-Guidelines` | Page: `ORG-WIKI > 01 Architecture Guidelines` |
| `02-Service-Catalog` | Page: `ORG-WIKI > 02 Service Catalog` (use page properties macro for inventory) |
| `03-Official-Templates` | Page: `ORG-WIKI > 03 Official Templates` (with child page per template) |
| Spoke | Space per service: `SVC-ORDER`, `SVC-DISPATCH` |
| `00-Home` | Space home page |
| `02-Architecture/ADRs` | Child page per ADR under `02 Architecture > ADRs` |

### Notion (Database/Page Hierarchy)

| Hub & Spoke | Notion Mapping |
|-------------|-----------------|
| Hub | Page: `Org Wiki` with sub-pages |
| `02-Service-Catalog` | Notion Database with properties: Repo URL, Squad, API, Status |
| Spoke | Page per service under `Services` parent page |
| ADRs | Notion Database with properties: Status, Date, Decision, Consequences |
| Templates | Notion templates (page templates per Spoke section) |

---

## 8. Validation & Compliance

Use this checklist to audit whether a repository's documentation complies with the Hub & Spoke standard.

### Spoke Compliance Checklist

- [ ] `/docs` folder exists at repository root
- [ ] `00-Home/README.md` exists with purpose, stack, and quickstart
- [ ] `01-Functional/` exists with business rules and use cases
- [ ] `02-Architecture/` exists with at least Context and Container C4 diagrams
- [ ] `02-Architecture/adrs/` exists with at least one ADR (if any decisions have been made)
- [ ] `03-Technical/` exists with API contract (OpenAPI/AsyncAPI)
- [ ] `03-Technical/` includes environment variable table
- [ ] `04-Security/` exists with RBAC matrix
- [ ] `05-Quality/` exists with test strategy
- [ ] `06-L2-Operations/` exists with deployment guide and migration procedures
- [ ] `06-L2-Operations/` includes rollback scripts for each migration
- [ ] `07-L1-Support/` exists with at least one runbook per critical alert
- [ ] `07-L1-Support/` includes escalation matrix with contact details
- [ ] `CHANGELOG.md` exists at repo root, follows Keep a Changelog format
- [ ] All ADRs follow the mandatory field structure (Title, Date, Status, Context, Decision, Consequences)
- [ ] All runbooks have copy-paste ready commands (no placeholders)
- [ ] All env var tables include Name, Description, Default, and Impact columns

### Hub Compliance Checklist

- [ ] `00-Vision-Strategy` exists and is current (reviewed within last 6 months)
- [ ] `01-Architecture-Guidelines` exists with approved patterns and Tech Radar
- [ ] `02-Service-Catalog` exists and lists all active services
- [ ] `03-Official-Templates` exists with master templates for all Spoke sections
- [ ] Service Catalog entries link to each Spoke's `/docs/00-Home`

Run `scripts/validate-spoke.ps1` for automated compliance checking.

---

## 9. Quick Start

### Scaffold a New Spoke (Repository Documentation)

```powershell
# Initialize /docs in a repository with all mandatory sections
.\scripts\init-spoke.ps1 -RepoPath "C:\repos\my-service" -ServiceName "Order Service" -Squad "Commerce"
```

### Scaffold a New Hub (Global Wiki)

```powershell
# Initialize a global Hub wiki with governance sections
.\scripts\init-hub.ps1 -OutputPath "C:\repos\org-wiki"
```

### Create a New ADR

```powershell
# Create a new ADR with the next sequential number
.\scripts\new-adr.ps1 -DocsPath "C:\repos\my-service\docs" -Title "Use PostgreSQL for event store"
```

### Validate Spoke Compliance

```powershell
# Check that a repo's /docs folder has all mandatory sections
.\scripts\validate-spoke.ps1 -RepoPath "C:\repos\my-service"
```

---

## 10. Anti-Patterns to Avoid

| Anti-Pattern | Why it's bad | What to do instead |
|--------------|-------------|-------------------|
| All docs in a single README | Becomes unwreadable as the service grows | Use the Spoke folder structure (00-07) |
| Architecture docs without diagrams | Text-only architecture is hard to follow | Use C4 Model diagrams (Context, Container, Component) |
| Runbooks with placeholders | L1 cannot use them at 3:00 AM | Every command must be copy-paste ready |
| ADRs without consequences | Decision rationale is lost | Always fill the Consequences field (positive + negative) |
| No rollback scripts for migrations | L2 cannot revert safely | Every migration must have a tested rollback script |
| Changelog as a git log dump | Not useful for humans | Use Keep a Changelog format with curated entries |
| L1 docs written for developers | L1 is not a developer — they need operator instructions | Write for a stressed operator with minimal system knowledge |
| Hub contains service-specific details | Hub becomes unmaintainable | Keep Hub to governance only; details go in Spokes |
| No escalation matrix | L1 doesn't know when to call L2 | Document SEV levels, response times, and contacts |
| Diagrams in proprietary tools only | Not everyone has the tool license | Use Mermaid/PlantUML (text-based) or export to PNG/SVG |
| Docs that duplicate code | Drift from reality | Link to code/API specs instead of copying |
| No "last reviewed" dates | Stale docs are worse than no docs | Add `Last reviewed: YYYY-MM-DD` to each section |

---

## 11. Supporting Files

This skill includes reference documentation, reusable templates, and working scripts beyond this `SKILL.md`.

### references/

Detailed deep-dive documentation for each standard:

| File | Content |
|------|---------|
| `references/hub-and-spoke-model.md` | Hub/Spoke governance model, responsibilities, sync rules, and promotion paths |
| `references/divio-framework.md` | The four Divio documentation types with examples per audience (Dev, L2, L1) |
| `references/c4-and-arc42.md` | C4 Model levels, arc42 sections, integration guide, and diagram tool recommendations |
| `references/adr-format.md` | ADR structure, lifecycle (Proposed → Accepted → Deprecated → Superseded), numbering, and storage |
| `references/changelog-and-commits.md` | Keep a Changelog format, Conventional Commits mapping, and PR-to-release traceability |

### assets/

Reusable templates and configuration snippets:

| File | Content |
|------|---------|
| `assets/hub-templates/00-vision-strategy.template.md` | Hub: Vision & Strategy master template |
| `assets/hub-templates/01-architecture-guidelines.template.md` | Hub: Architecture Guidelines master template |
| `assets/hub-templates/02-service-catalog.template.md` | Hub: Service Catalog master template |
| `assets/spoke-templates/00-home.template.md` | Spoke: Home/README template with onboarding tutorial |
| `assets/spoke-templates/01-functional.template.md` | Spoke: Functional documentation template |
| `assets/spoke-templates/02-architecture.template.md` | Spoke: Architecture template (C4 + arc42 + ADR index) |
| `assets/spoke-templates/03-technical.template.md` | Spoke: Technical reference template (API, env vars, data model) |
| `assets/spoke-templates/04-security.template.md` | Spoke: Security template (RBAC, secrets, compliance) |
| `assets/spoke-templates/05-quality.template.md` | Spoke: Quality template (test strategy, coverage, CI gates) |
| `assets/spoke-templates/06-l2-operations.template.md` | Spoke: L2 Operations template (deploy, migrations, env config) |
| `assets/spoke-templates/07-l1-support.template.md` | Spoke: L1 Support template (runbooks, alerts, escalation) |
| `assets/spoke-templates/CHANGELOG.template.md` | Spoke: CHANGELOG template (Keep a Changelog format) |
| `assets/adr.template.md` | Single ADR record template with full lifecycle fields |
| `assets/runbook.template.md` | L1 runbook template with symptom/actions/verification/escalation structure |
| `assets/env-var-matrix.template.md` | Environment variable & feature flag matrix template |

### scripts/

Working scripts for scaffolding and validation:

| File | Content |
|------|---------|
| `scripts/init-hub.ps1` | Scaffolds a global Hub wiki with governance sections from templates |
| `scripts/init-spoke.ps1` | Scaffolds a `/docs` folder in a repo with all 8 Spoke sections + CHANGELOG |
| `scripts/validate-spoke.ps1` | Validates that a repo's `/docs` folder has all mandatory sections (compliance check) |
| `scripts/new-adr.ps1` | Creates a new ADR file with the next sequential number and proper frontmatter |
| `scripts/README.md` | Detailed documentation for all scripts |

See `README.md` in the skill root for a human-readable overview of the entire skill.

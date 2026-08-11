# Hub & Spoke Model — Deep Dive

The Hub & Spoke model separates centralized governance (Hub) from distributed, repo-level implementation details (Spoke). This document covers responsibilities, sync rules, and promotion paths.

## Model Overview

```
                    HUB (Global Project Wiki)
                   +---------------------------+
                   |  00-Vision-Strategy       |  ← Tech roadmap, team topologies
                   |  01-Architecture-Guidelines|  ← Approved patterns, Tech Radar
                   |  02-Service-Catalog       |  ← Live inventory of services
                   |  03-Official-Templates    |  ← Master templates for Spokes
                   +---------------------------+
                          /    |    \
                        /      |      \
                      /        |        \
                    /          |          \
    SPOKE A      SPOKE B      SPOKE C      SPOKE D
  /docs          /docs        /docs        /docs
  Service A      Service B    Service C    Service D
```

## Hub Level

### Purpose

The Hub provides cross-cutting governance that applies to all squads and services. It is the single source of truth for standards, templates, and the service inventory.

### Sections

#### 00-Vision-Strategy

**Owner:** Architecture Council

**Content:**
- Technology roadmap (1-2 year horizon)
- Team topologies (stream-aligned, platform, enabling, complicated-subsystem teams)
- Overarching principles (API First, Event-Driven, Cloud-Native, etc.)
- Strategic initiatives and their status

**Update cadence:** Quarterly review, continuous updates

#### 01-Architecture-Guidelines

**Owner:** Architecture Council

**Content:**
- Approved design patterns (with examples and anti-patterns)
- Integration standards (REST conventions, event schema standards, messaging patterns)
- Tech Radar (Adopt / Trial / Assess / Hold for each technology)
- Security baselines (auth standards, encryption requirements, secret management)
- Data governance (storage standards, retention policies, PII handling)

**Update cadence:** Monthly review, on-demand updates for new decisions

#### 02-Service-Catalog

**Owner:** Platform Team

**Content:**
- Live inventory of all repositories and services
- Per service: name, description, repo URL, squad owner, API endpoints, status (production/staging/deprecated), dependencies
- Links to each service's Spoke `/docs/00-Home`

**Update cadence:** Auto-updated from Spoke metadata; manual review monthly

#### 03-Official-Templates

**Owner:** Documentation Guild

**Content:**
- Master templates for all Spoke sections (00-07 + CHANGELOG)
- ADR template
- Runbook template
- Environment variable matrix template

**Update cadence:** On-demand when standards change; versioned with dates

---

## Spoke Level

### Purpose

Each Spoke lives alongside the code in a repository's `/docs` folder. It contains the implementation details specific to that service. Spokes never redefine structure — they fill in content using Hub templates.

### Mandatory Sections

| Section | Folder | Primary Audience | Divio Category |
|---------|--------|-----------------|----------------|
| 00-Home | `/docs/00-home/` | Dev (new joiners) | Tutorial |
| 01-Functional | `/docs/01-functional/` | Dev, L2 | Explanation |
| 02-Architecture | `/docs/02-architecture/` | Dev, L2 | Explanation |
| 03-Technical | `/docs/03-technical/` | Dev, L2 | Reference |
| 04-Security | `/docs/04-security/` | Dev, L2, Security | Reference |
| 05-Quality | `/docs/05-quality/` | Dev, QA | How-To Guide |
| 06-L2-Operations | `/docs/06-l2-operations/` | L2 Operations | How-To Guide |
| 07-L1-Support | `/docs/07-l1-support/` | L1 Support (24x7) | How-To Guide |
| CHANGELOG | `/CHANGELOG.md` (repo root) | Dev, L2 | Reference |

### File Naming Convention

```
docs/
  00-home/
    README.md                    # Purpose, stack, quickstart
    onboarding.md               # Divio Tutorial for new developers
  01-functional/
    README.md                   # Business rules overview
    use-cases.md                # Key user journeys
    glossary.md                 # Domain terms
  02-architecture/
    README.md                   # Architecture overview (arc42)
    c4-context.md               # C4 Context diagram
    c4-container.md             # C4 Container diagram
    c4-component.md             # C4 Component diagram (optional for small services)
    adrs/
      ADR-001-short-title.md
      ADR-002-another-decision.md
  03-technical/
    README.md                   # Technical reference index
    api-contract.md             # Link to OpenAPI/AsyncAPI spec
    env-vars.md                 # Environment variable table
    feature-flags.md            # Feature flag table
    data-model.md               # ER diagram or schema description
  04-security/
    README.md                   # Security overview
    rbac-matrix.md              # Role x Permission table
    secrets-management.md       # Where secrets live, rotation policy
    compliance.md               # GDPR, SOC2, PCI-DSS compliance notes
  05-quality/
    README.md                   # Quality overview
    test-strategy.md            # Unit, Integration, E2E strategy
    coverage.md                 # Coverage goals per module
    ci-gates.md                 # What must pass before merge
  06-l2-operations/
    README.md                   # L2 Operations overview
    deployment.md               # CI/CD pipeline, manual deploys, emergency bypass
    db-migrations.md            # Migration procedures, rollback scripts, tuning
    env-config.md               # Env var and feature flag tables
  07-l1-support/
    README.md                   # L1 Support overview
    runbooks/
      rb-001-high-cpu.md
      rb-002-dlq-purge.md
      rb-003-pod-crashloop.md
    alerts.md                   # Alert catalog with impact and actions
    troubleshooting.md          # Decision trees for known failures
    escalation-matrix.md        # SEV levels, SLAs, contacts
```

---

## Governance Rules

### Rule 1: Hub Owns Templates & Standards

Spokes must not redefine the documentation structure. They use the templates from `Hub/03-Official-Templates` and fill in service-specific content.

**Violation example:** A Spoke that creates its own section numbering (`10-My-Custom-Section`) instead of using the standard 00-07.

### Rule 2: Spokes Own Implementation Details

The Hub never contains service-specific operational procedures. If a procedure applies to only one service, it belongs in that service's Spoke.

**Violation example:** The Hub containing "How to deploy the Order Service" — this belongs in `Order-Service/docs/06-l2-operations/deployment.md`.

### Rule 3: Spokes Reference Hub Templates

Each Spoke's `00-Home/README.md` links back to the Hub's `03-Official-Templates` so readers can find the source of truth for the structure.

### Rule 4: Hub Catalog Auto-Updates

The `02-Service-Catalog` is populated from Spoke metadata. Each Spoke should include a `docs/meta.json` (or equivalent) with:

```json
{
  "serviceName": "Order Service",
  "squad": "Commerce",
  "repoUrl": "https://github.com/org/order-service",
  "apiEndpoints": ["https://api.example.com/orders", "https://api.example.com/orders/{id}"],
  "status": "production",
  "dependencies": ["Payment Service", "Inventory Service", "PostgreSQL", "Kafka"]
}
```

### Rule 5: ADR Promotion

Spoke ADRs that affect global standards are promoted to Hub `01-Architecture-Guidelines`. The promotion process:

1. Spoke creates ADR with status `Proposed`.
2. Architecture Council reviews.
3. If accepted as a global standard, the ADR is copied to Hub `01-Architecture-Guidelines/adrs/` with status `Accepted`.
4. The original Spoke ADR is updated with a link: `Promoted to Hub: [ADR-NNN]`.

---

## Sync Rules

### Hub → Spoke (Top-Down)

- Template changes propagate to Spokes on next documentation review.
- Architecture guideline changes trigger a compliance audit of all Spokes.
- Tech Radar changes trigger ADR reviews in affected Spokes.

### Spoke → Hub (Bottom-Up)

- New services must be added to `02-Service-Catalog` before going to production.
- ADRs that affect global standards are promoted (see Rule 5 above).
- Spoke metadata (`meta.json`) feeds the auto-updated Service Catalog.

---

## Responsibilities Matrix (RACI)

| Activity | Architecture Council | Platform Team | Documentation Guild | Squad | L2 Ops | L1 Support |
|----------|---------------------|---------------|---------------------|-------|--------|------------|
| Hub Vision & Strategy | **R/A** | C | C | C | I | I |
| Hub Architecture Guidelines | **R/A** | C | C | C | C | I |
| Hub Service Catalog | C | **R/A** | I | C (provide metadata) | I | I |
| Hub Official Templates | C | C | **R/A** | C | C | C |
| Spoke 00-Home | I | I | C | **R/A** | I | I |
| Spoke 01-Functional | I | I | I | **R/A** | C | I |
| Spoke 02-Architecture | C | I | I | **R/A** | C | I |
| Spoke 03-Technical | I | I | I | **R/A** | C | I |
| Spoke 04-Security | C | I | I | **R/A** | C | C |
| Spoke 05-Quality | I | I | I | **R/A** | I | I |
| Spoke 06-L2-Operations | C | C | I | C | **R/A** | I |
| Spoke 07-L1-Support | I | I | I | C | C | **R/A** |
| Spoke CHANGELOG | I | I | I | **R/A** | C | I |

**R** = Responsible, **A** = Accountable, **C** = Consulted, **I** = Informed

---

## Common Pitfalls

| Pitfall | Why it's bad | What to do instead |
|---------|-------------|-------------------|
| Hub contains service-specific details | Hub becomes unmaintainable | Keep Hub to governance only; details go in Spokes |
| Spokes redefine structure | Inconsistency across services | Use Hub templates; only fill in content |
| No Service Catalog entry for a service | Service is invisible to the org | Add to catalog before production deploy |
| ADRs not promoted to Hub | Global decisions are lost | Follow the promotion process (Rule 5) |
| No `meta.json` in Spoke | Catalog cannot auto-update | Include metadata file in every Spoke |
| Spoke docs not linked from Hub | Readers can't navigate from Hub to Spoke | Service Catalog must link to each Spoke's `00-Home` |

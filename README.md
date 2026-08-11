# Wiki Generator 4All Skill

Platform-agnostic Hub & Spoke documentation standard for global project management. Integrates arc42, C4 Model, ADRs, and Divio's framework, focusing on Dev, L2 Operations, and L1 Support (24x7).

## What This Skill Provides

A documentation standard that separates centralized governance (Hub) from distributed, repo-level details (Spoke). Designed for agile squads and modern architectures (microservices, event-driven).

The skill defines **two levels** and **four documentation standards**:

### Hub & Spoke Model

```
                    HUB (Global Project Wiki)
                   +---------------------------+
                   |  00-Vision-Strategy       |
                   |  01-Architecture-Guidelines|
                   |  02-Service-Catalog       |
                   |  03-Official-Templates    |
                   +---------------------------+
                          /    |    \
                    SPOKE A   SPOKE B   SPOKE C
                    /docs     /docs     /docs
```

- **Hub** (global): Governance, standards, templates, service catalog.
- **Spoke** (per repo): 8 mandatory documentation sections + CHANGELOG.

### Documentation Standards

| Standard | Purpose |
|----------|---------|
| arc42 | Software architecture documentation (12 sections) |
| C4 Model | Architecture diagrams (Context, Container, Component, Code) |
| ADRs | Architecture Decision Records (Title, Date, Status, Context, Decision, Consequences) |
| Divio Framework | Documentation types (Tutorials, How-To Guides, Reference, Explanation) |
| Keep a Changelog | Versioned release notes |
| Conventional Commits | PR-to-release traceability |

### Three Target Audiences

| Audience | Role | Documentation Focus |
|----------|------|---------------------|
| **Dev** | Writes and maintains code | Onboarding, architecture, API contracts, test strategy |
| **L2 Operations** | Deployments, configs, migrations | CI/CD guides, DB procedures, env config, changelogs |
| **L1 Support (24x7)** | System survival at 3:00 AM | Runbooks, alerts, troubleshooting, escalation |

## When to Use

- Setting up documentation for a new project or repository
- Creating a global project wiki (Hub) or repo-level docs (Spoke)
- Writing L2 Operations or L1 Support (24x7) documentation
- Creating ADRs, runbooks, or architecture docs (C4 / arc42)
- Auditing documentation compliance against the Hub & Spoke standard
- Adapting documentation structure to Git, Confluence, or Notion
- Onboarding a new squad into an existing documentation ecosystem

## Installation

This skill is designed to be installed as an agent skill. Place the `wiki-generator-4all/` folder in your skills directory:

```
~/.agents/skills/wiki-generator-4all/
```

Or install from the source repository:

```bash
devin skill install https://github.com/4all-lat/wiki-generator-4all
```

## Usage

The skill is invoked automatically by the AI agent when the user's request matches any of the "When to Use" scenarios above. You can also explicitly trigger it:

```
Use the wiki-generator-4all skill to set up documentation for this service.
```

### Quick Start

Scaffold a new Spoke (repo documentation):

```powershell
.\scripts\init-spoke.ps1 -RepoPath "C:\repos\my-service" -ServiceName "Order Service" -Squad "Commerce"
```

Scaffold a new Hub (global wiki):

```powershell
.\scripts\init-hub.ps1 -OutputPath "C:\repos\org-wiki"
```

Create a new ADR:

```powershell
.\scripts\new-adr.ps1 -DocsPath "C:\repos\my-service\docs" -Title "Use PostgreSQL for event store"
```

Validate Spoke compliance:

```powershell
.\scripts\validate-spoke.ps1 -RepoPath "C:\repos\my-service"
```

## Directory Structure

```
wiki-generator-4all/
  SKILL.md                                    # Main skill definition (agent-invocable)
  README.md                                   # This file — human-readable overview
  references/                                 # Detailed reference documentation
    hub-and-spoke-model.md                    # Hub/Spoke governance, responsibilities, sync
    divio-framework.md                        # Tutorials / How-To / Reference / Explanation deep dive
    c4-and-arc42.md                           # C4 Model levels + arc42 sections + diagram tools
    adr-format.md                             # ADR structure, lifecycle, numbering, storage
    changelog-and-commits.md                  # Keep a Changelog + Conventional Commits mapping
  assets/                                     # Reusable templates
    hub-templates/                            # Hub level master templates
      00-vision-strategy.template.md
      01-architecture-guidelines.template.md
      02-service-catalog.template.md
    spoke-templates/                          # Spoke level section templates
      00-home.template.md
      01-functional.template.md
      02-architecture.template.md
      03-technical.template.md
      04-security.template.md
      05-quality.template.md
      06-l2-operations.template.md
      07-l1-support.template.md
      CHANGELOG.template.md
    adr.template.md                           # Single ADR record template
    runbook.template.md                       # L1 runbook template
    env-var-matrix.template.md                # Environment variable & feature flag matrix
  scripts/                                    # Working scripts for scaffolding and validation
    init-hub.ps1                              # Scaffold a global Hub wiki
    init-spoke.ps1                            # Scaffold a /docs folder in a repo
    validate-spoke.ps1                        # Validate Spoke compliance
    new-adr.ps1                               # Create a new ADR with sequential numbering
    README.md                                 # Scripts documentation
```

## Spoke Mandatory Sections

| Section | Primary Audience | Divio Category | Content |
|---------|-----------------|----------------|---------|
| `00-Home` | Dev | Tutorial | Purpose, stack, quickstart, onboarding |
| `01-Functional` | Dev, L2 | Explanation | Business rules, use cases, domain logic |
| `02-Architecture` | Dev, L2 | Explanation | C4 diagrams, arc42, ADRs |
| `03-Technical` | Dev, L2 | Reference | API contracts, env vars, data model |
| `04-Security` | Dev, L2 | Reference | RBAC, secrets, compliance |
| `05-Quality` | Dev | How-To | Test strategy, coverage, CI gates |
| `06-L2-Operations` | L2 | How-To | Deployments, migrations, env config |
| `07-L1-Support` | L1 | How-To | Runbooks, alerts, escalation |
| `CHANGELOG.md` | Dev, L2 | Reference | Versioned release notes |

## Platform Adaptation

| Platform | Hub | Spoke | Diagrams |
|----------|-----|-------|----------|
| Git | Dedicated `org-wiki` repo | `/docs` folder in each service repo | Mermaid, PlantUML, Excalidraw |
| Confluence | Space `ORG-WIKI` | Space per service `SVC-*` | Gliffy, Draw.io |
| Notion | Page `Org Wiki` + databases | Page per service under `Services` | Notion embeds, Mermaid |

## License

MIT — See [LICENSE](LICENSE) file.

Copyright (c) 2026 4all.lat by Juan Francisco Asserella

Repository: https://github.com/4all-lat/wiki-generator-4all

# Scripts — Wiki Generator 4All

This directory contains working scripts for scaffolding Hub & Spoke documentation and validating compliance.

## init-hub.ps1

Scaffolds a global Hub wiki with governance sections from templates.

### Prerequisites

- PowerShell 5.1+ (Windows) or PowerShell Core 7+ (cross-platform)
- The `wiki-generator-4all` skill installed with `assets/hub-templates/` and `assets/spoke-templates/`

### Usage

```powershell
.\init-hub.ps1 -OutputPath "C:\repos\org-wiki"
```

### Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `OutputPath` | string | No | `.` | Directory where the Hub wiki will be created |

### What It Creates

```
hub-wiki/
  README.md
  00-vision-strategy/
    README.md
  01-architecture-guidelines/
    README.md
    adrs/
  02-service-catalog/
    README.md
  03-official-templates/
    hub-templates/
      00-vision-strategy.template.md
      01-architecture-guidelines.template.md
      02-service-catalog.template.md
    spoke-templates/
      00-home.template.md
      ... (all 9 spoke templates)
    adr.template.md
    runbook.template.md
    env-var-matrix.template.md
```

---

## init-spoke.ps1

Scaffolds a `/docs` folder in a repository with all mandatory Spoke sections + CHANGELOG.

### Prerequisites

- PowerShell 5.1+ or PowerShell Core 7+
- The `wiki-generator-4all` skill installed with `assets/spoke-templates/`
- The target repository must exist (but not have a `/docs` folder yet)

### Usage

```powershell
.\init-spoke.ps1 -RepoPath "C:\repos\my-service" -ServiceName "Order Service" -Squad "Commerce"
```

### Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `RepoPath` | string | Yes | — | Path to the repository root |
| `ServiceName` | string | Yes | — | Name of the service |
| `Squad` | string | No | `""` | Name of the owning squad |

### What It Creates

```
[repo]/
  CHANGELOG.md
  docs/
    meta.json
    00-home/
      README.md
    01-functional/
      README.md
    02-architecture/
      README.md
      adrs/
        README.md (ADR index)
    03-technical/
      README.md
    04-security/
      README.md
    05-quality/
      README.md
    06-l2-operations/
      README.md
    07-l1-support/
      README.md
      runbooks/
        README.md (runbook template)
```

The `[SERVICE NAME]` placeholder in all templates is replaced with the actual service name.

### Post-Setup Steps

1. Fill in each section's `README.md` with service-specific content
2. Update `meta.json` with service metadata for the Hub Service Catalog
3. Create ADRs: `.\new-adr.ps1 -DocsPath "docs" -Title "..."`
4. Create runbooks in `07-l1-support/runbooks/`
5. Validate compliance: `.\validate-spoke.ps1 -RepoPath "."`

---

## validate-spoke.ps1

Validates that a repository's `/docs` folder complies with the Hub & Spoke standard.

### Prerequisites

- PowerShell 5.1+ or PowerShell Core 7+
- The repository must have a `/docs` folder (run `init-spoke.ps1` first)

### Usage

```powershell
.\validate-spoke.ps1 -RepoPath "C:\repos\my-service"
```

### Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `RepoPath` | string | Yes | — | Path to the repository root |

### What It Checks

**Structure Checks:**
- All 8 mandatory Spoke sections (00-Home through 07-L1-Support) with README.md
- `02-architecture/adrs/` folder with README.md (ADR index)
- `07-l1-support/runbooks/` folder
- `CHANGELOG.md` at repo root
- `meta.json` (recommended)

**Content Checks:**
- `00-Home` has Purpose, Stack, and Quickstart sections
- `03-Technical` has environment variables table
- `04-Security` has RBAC matrix
- `06-L2-Operations` has deployment, migration, and rollback sections
- `07-L1-Support` has runbook index, escalation matrix, and alert catalog
- `CHANGELOG.md` follows Keep a Changelog format with `[Unreleased]` section

**ADR Checks:**
- All ADR files have mandatory fields (Status, Date, Context, Decision, Consequences)

**Runbook Checks:**
- At least one runbook file exists in `07-l1-support/runbooks/`

### Output

The script outputs a compliance report with:
- Passed / Failed / Warnings counts
- Compliance score (%)
- List of failed items

**Exit codes:**
- `0` — Compliant (no failures; warnings may exist)
- `1` — Non-compliant (one or more mandatory checks failed)

### CI Integration

```yaml
# GitHub Actions
- name: Validate Spoke Compliance
  run: .\scripts\validate-spoke.ps1 -RepoPath .
  shell: pwsh

# Azure DevOps
- task: PowerShell@2
  displayName: 'Validate Spoke Compliance'
  inputs:
    filePath: '$(Build.SourcesDirectory)\scripts\validate-spoke.ps1'
    arguments: '-RepoPath $(Build.SourcesDirectory)'
```

---

## new-adr.ps1

Creates a new ADR file with the next sequential number and proper frontmatter.

### Prerequisites

- PowerShell 5.1+ or PowerShell Core 7+
- The repository must have `docs/02-architecture/adrs/` (run `init-spoke.ps1` first)
- The `wiki-generator-4all` skill installed with `assets/adr.template.md`

### Usage

```powershell
.\new-adr.ps1 -DocsPath "C:\repos\my-service\docs" -Title "Use PostgreSQL for event store"
```

### Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `DocsPath` | string | Yes | — | Path to the repository's `/docs` folder |
| `Title` | string | Yes | — | Title of the ADR (converted to kebab-case for filename) |
| `Status` | `Proposed` \| `Accepted` | No | `Proposed` | Initial status |

### What It Does

1. Scans `docs/02-architecture/adrs/` for existing ADR files
2. Determines the next sequential number (ADR-001, ADR-002, ...)
3. Converts the title to kebab-case for the filename
4. Creates the ADR file from the template with:
   - Number, title, date, and status filled in
   - Author set to current user
   - All other fields marked as TODO
5. Updates the ADR index (`adrs/README.md`) with the new entry

### Example

```powershell
.\new-adr.ps1 -DocsPath "docs" -Title "Use PostgreSQL for event store"
# Creates: docs/02-architecture/adrs/ADR-001-use-postgresql-for-event-store.md

.\new-adr.ps1 -DocsPath "docs" -Title "Adopt CQRS for order queries"
# Creates: docs/02-architecture/adrs/ADR-002-adopt-cqrs-for-order-queries.md
```

### Post-Creation Steps

1. Fill in the **Context** section (forces, constraints, alternatives)
2. Fill in the **Decision** section (what was decided and why)
3. Fill in the **Consequences** section (positive + negative impact)
4. Add tags and reviewers
5. Update Status to `Accepted` once approved by the Architecture Council

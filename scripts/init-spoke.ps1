<#
.SYNOPSIS
    Scaffolds a /docs folder in a repository with all mandatory Spoke sections.

.DESCRIPTION
    Creates the Spoke-level documentation structure (00-Home through 07-L1-Support
    + CHANGELOG.md) using the templates from the wiki-generator-4all skill.
    Also creates a meta.json file for Hub Service Catalog integration.

.PARAMETER RepoPath
    Path to the repository root where /docs will be created.

.PARAMETER ServiceName
    Name of the service (e.g., "Order Service").

.PARAMETER Squad
    Name of the squad that owns this service (e.g., "Commerce").

.EXAMPLE
    .\init-spoke.ps1 -RepoPath "C:\repos\my-service" -ServiceName "Order Service" -Squad "Commerce"
    Creates /docs with all Spoke sections in the specified repository.
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,

    [Parameter(Mandatory = $true)]
    [string]$ServiceName,

    [Parameter(Mandatory = $false)]
    [string]$Squad = ""
)

$ErrorActionPreference = "Stop"

# Resolve skill assets path
$skillRoot = $PSScriptRoot | Split-Path -Parent
$spokeTemplatesPath = Join-Path $skillRoot "assets\spoke-templates"
$standaloneAssetsPath = Join-Path $skillRoot "assets"

if (-not (Test-Path $spokeTemplatesPath)) {
    Write-Error "Spoke templates not found at: $spokeTemplatesPath"
    exit 1
}

if (-not (Test-Path $RepoPath)) {
    Write-Error "Repository path does not exist: $RepoPath"
    exit 1
}

$docsPath = Join-Path $RepoPath "docs"

Write-Host ""
Write-Host "Spoke Documentation Initializer" -ForegroundColor Cyan
Write-Host "  Repo:        $RepoPath" -ForegroundColor Gray
Write-Host "  Service:     $ServiceName" -ForegroundColor Gray
Write-Host "  Squad:       $Squad" -ForegroundColor Gray
Write-Host "  Docs path:   $docsPath" -ForegroundColor Gray
Write-Host ""

if (Test-Path $docsPath) {
    Write-Error "docs/ folder already exists: $docsPath"
    Write-Host "Use validate-spoke.ps1 to check compliance of existing docs." -ForegroundColor Yellow
    exit 1
}

# Create directory structure
$directories = @(
    "00-home",
    "01-functional",
    "02-architecture",
    "02-architecture/adrs",
    "03-technical",
    "04-security",
    "05-quality",
    "06-l2-operations",
    "07-l1-support",
    "07-l1-support/runbooks"
)

Write-Host "[1/3] Creating directory structure..." -ForegroundColor Yellow
foreach ($dir in $directories) {
    $fullPath = Join-Path $docsPath $dir
    New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
    Write-Host "  - $dir/" -ForegroundColor Gray
}

# Copy Spoke templates
Write-Host "[2/3] Copying section templates..." -ForegroundColor Yellow

$templateMapping = @{
    "00-home.template.md"             = "00-home/README.md"
    "01-functional.template.md"       = "01-functional/README.md"
    "02-architecture.template.md"     = "02-architecture/README.md"
    "03-technical.template.md"        = "03-technical/README.md"
    "04-security.template.md"         = "04-security/README.md"
    "05-quality.template.md"          = "05-quality/README.md"
    "06-l2-operations.template.md"    = "06-l2-operations/README.md"
    "07-l1-support.template.md"       = "07-l1-support/README.md"
}

foreach ($template in $templateMapping.Keys) {
    $srcPath = Join-Path $spokeTemplatesPath $template
    $destPath = Join-Path $docsPath $templateMapping[$template]
    if (Test-Path $srcPath) {
        # Replace [SERVICE NAME] placeholder with actual service name
        $content = Get-Content -Path $srcPath -Raw
        $content = $content -replace '\[SERVICE NAME\]', $ServiceName
        Set-Content -Path $destPath -Value $content
        Write-Host "  - $($templateMapping[$template])" -ForegroundColor Gray
    }
}

# Copy CHANGELOG to repo root
$changelogSrc = Join-Path $spokeTemplatesPath "CHANGELOG.template.md"
$changelogDest = Join-Path $RepoPath "CHANGELOG.md"
if (Test-Path $changelogSrc) {
    Copy-Item -Path $changelogSrc -Destination $changelogDest -Force
    Write-Host "  - CHANGELOG.md (repo root)" -ForegroundColor Gray
}

# Copy ADR template to adrs folder
$adrTemplateSrc = Join-Path $standaloneAssetsPath "adr.template.md"
$adrTemplateDest = Join-Path $docsPath "02-architecture\adrs\README.md"
if (Test-Path $adrTemplateSrc) {
    # Create ADR index instead of copying the template as README
    $adrIndex = @"
# Architecture Decision Records

| # | Title | Status | Date | Superseded By |
|---|-------|--------|------|---------------|
| — | (no ADRs yet) | — | — | — |

## ADR Template

See the Hub Official Templates: [adr.template.md](../../../../hub-wiki/03-official-templates/adr.template.md)

## How to Create a New ADR

Use the new-adr.ps1 script:

```powershell
.\scripts\new-adr.ps1 -DocsPath "$docsPath" -Title "Your decision title"
```
"@
    Set-Content -Path $adrIndex -Value $adrIndex
    Write-Host "  - 02-architecture/adrs/README.md (ADR index)" -ForegroundColor Gray
}

# Copy runbook template to runbooks folder
$runbookTemplateSrc = Join-Path $standaloneAssetsPath "runbook.template.md"
$runbookTemplateDest = Join-Path $docsPath "07-l1-support\runbooks\README.md"
if (Test-Path $runbookTemplateSrc) {
    Copy-Item -Path $runbookTemplateSrc -Destination $runbookTemplateDest -Force
    Write-Host "  - 07-l1-support/runbooks/README.md (runbook template)" -ForegroundColor Gray
}

# Create meta.json for Hub Service Catalog
Write-Host "[3/3] Creating meta.json..." -ForegroundColor Yellow
$metaJson = @"
{
  "serviceName": "$ServiceName",
  "description": "TODO: Add 1-2 sentence description.",
  "squad": "$Squad",
  "repoUrl": "TODO: Add repo URL",
  "apiEndpoints": [],
  "apiSpec": "TODO: Add OpenAPI/AsyncAPI spec URL",
  "status": "development",
  "stack": {
    "language": "TODO",
    "framework": "TODO",
    "database": "TODO",
    "broker": "TODO"
  },
  "dependencies": [],
  "oncallSchedule": "TODO: Add PagerDuty link",
  "lastDeployed": null,
  "sla": "TODO: Define SLA"
}
"@
Set-Content -Path (Join-Path $docsPath "meta.json") -Value $metaJson
Write-Host "  - meta.json" -ForegroundColor Gray

Write-Host ""
Write-Host "Done! Spoke documentation created at: $docsPath" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Fill in each section's README.md with service-specific content" -ForegroundColor Gray
Write-Host "  2. Update meta.json with service metadata for the Hub catalog" -ForegroundColor Gray
Write-Host "  3. Create ADRs: .\scripts\new-adr.ps1 -DocsPath '$docsPath' -Title '...'" -ForegroundColor Gray
Write-Host "  4. Create runbooks in 07-l1-support/runbooks/" -ForegroundColor Gray
Write-Host "  5. Validate compliance: .\scripts\validate-spoke.ps1 -RepoPath '$RepoPath'" -ForegroundColor Gray
Write-Host ""

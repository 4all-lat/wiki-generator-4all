<#
.SYNOPSIS
    Creates a new ADR file with the next sequential number and proper frontmatter.

.DESCRIPTION
    Scans the docs/02-architecture/adrs/ folder for existing ADRs, determines
    the next sequential number, and creates a new ADR file from the template.

.PARAMETER DocsPath
    Path to the repository's /docs folder.

.PARAMETER Title
    Title of the ADR (will be converted to kebab-case for the filename).

.PARAMETER Status
    Initial status of the ADR. Defaults to "Proposed".

.EXAMPLE
    .\new-adr.ps1 -DocsPath "C:\repos\my-service\docs" -Title "Use PostgreSQL for event store"
    Creates ADR-001-use-postgresql-for-event-store.md (or next available number).

.EXAMPLE
    .\new-adr.ps1 -DocsPath "C:\repos\my-service\docs" -Title "Adopt CQRS" -Status "Accepted"
    Creates the ADR with status "Accepted".
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$DocsPath,

    [Parameter(Mandatory = $true)]
    [string]$Title,

    [Parameter(Mandatory = $false)]
    [ValidateSet("Proposed", "Accepted")]
    [string]$Status = "Proposed"
)

$ErrorActionPreference = "Stop"

# Resolve paths
$adrPath = Join-Path $DocsPath "02-architecture\adrs"
$skillRoot = $PSScriptRoot | Split-Path -Parent
$adrTemplatePath = Join-Path $skillRoot "assets\adr.template.md"

if (-not (Test-Path $adrPath)) {
    Write-Error "ADRs folder not found: $adrPath"
    Write-Host "Run init-spoke.ps1 first to create the Spoke documentation structure." -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $adrTemplatePath)) {
    Write-Error "ADR template not found: $adrTemplatePath"
    exit 1
}

# Find next ADR number
$existingAdrs = Get-ChildItem -Path $adrPath -Filter "ADR-*.md" -ErrorAction SilentlyContinue
$nextNumber = 1
if ($existingAdrs) {
    $numbers = $existingAdrs | ForEach-Object {
        if ($_.Name -match "ADR-(\d+)") { [int]$Matches[1] }
    }
    if ($numbers) {
        $nextNumber = ($numbers | Measure-Object -Maximum).Maximum + 1
    }
}

$numberStr = $nextNumber.ToString("000")

# Convert title to kebab-case for filename
$kebabTitle = $Title.ToLower() -replace '[^a-z0-9\s-]', '' -replace '\s+', '-' -replace '-+', '-' -replace '^-|-$', ''
$fileName = "ADR-$numberStr-$kebabTitle.md"
$filePath = Join-Path $adrPath $fileName

# Check if file already exists
if (Test-Path $filePath) {
    Write-Error "ADR file already exists: $filePath"
    exit 1
}

# Read template and replace placeholders
$templateContent = Get-Content -Path $adrTemplatePath -Raw
$today = Get-Date -Format "yyyy-MM-dd"

$adrContent = $templateContent `
    -replace 'ADR-NNN: \[Short Title in Kebab Case\]', "ADR-$numberStr`: $Title" `
    -replace 'YYYY-MM-DD', $today `
    -replace 'Proposed \| Accepted \| Deprecated \| Superseded', $Status `
    -replace '\[author@example\.com\]', "$env:USERNAME@example.com" `
    -replace '\[reviewer@example\.com\]', "TODO: reviewer@example.com" `
    -replace '\[comma-separated, e\.g\., database, security, messaging\]', "TODO: add tags"

Set-Content -Path $filePath -Value $adrContent

Write-Host ""
Write-Host "ADR Created" -ForegroundColor Green
Write-Host "  File:   $filePath" -ForegroundColor Gray
Write-Host "  Number: ADR-$numberStr" -ForegroundColor Gray
Write-Host "  Title:  $Title" -ForegroundColor Gray
Write-Host "  Status: $Status" -ForegroundColor Gray
Write-Host "  Date:   $today" -ForegroundColor Gray
Write-Host ""

# Update ADR index
$indexFilePath = Join-Path $adrPath "README.md"
if (Test-Path $indexFilePath) {
    $indexContent = Get-Content -Path $indexFilePath -Raw
    # Add new row to the table (before the last row if it's a placeholder, or after the header)
    $newRow = "| $numberStr | $Title | $Status | $today | — |"

    # Try to replace placeholder row
    if ($indexContent -match '\| — \| \(no ADRs yet\) \| — \| — \| — \|') {
        $indexContent = $indexContent -replace '\| — \| \(no ADRs yet\) \| — \| — \| — \|', $newRow
    } else {
        # Insert after the table header separator
        $indexContent = $indexContent -replace '(\|---\|---\|---\|---\|---\|\r?\n)', "`$1$newRow`n"
    }
    Set-Content -Path $indexFilePath -Value $indexContent
    Write-Host "  ADR index updated: $indexFilePath" -ForegroundColor Gray
}

Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Fill in the Context section (forces, constraints, alternatives)" -ForegroundColor Gray
Write-Host "  2. Fill in the Decision section (what was decided)" -ForegroundColor Gray
Write-Host "  3. Fill in the Consequences section (positive + negative impact)" -ForegroundColor Gray
Write-Host "  4. Update Status to 'Accepted' once approved" -ForegroundColor Gray
Write-Host ""

<#
.SYNOPSIS
    Validates that a repository's /docs folder complies with the Hub & Spoke standard.

.DESCRIPTION
    Checks for the presence of all mandatory Spoke sections (00-Home through
    07-L1-Support), CHANGELOG.md, meta.json, and ADR index. Reports missing
    files and compliance score.

.PARAMETER RepoPath
    Path to the repository root to validate.

.EXAMPLE
    .\validate-spoke.ps1 -RepoPath "C:\repos\my-service"
    Validates the Spoke documentation compliance of the specified repository.
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $RepoPath)) {
    Write-Error "Repository path does not exist: $RepoPath"
    exit 1
}

$docsPath = Join-Path $RepoPath "docs"

Write-Host ""
Write-Host "Spoke Compliance Validator" -ForegroundColor Cyan
Write-Host "  Repo: $RepoPath" -ForegroundColor Gray
Write-Host ""

if (-not (Test-Path $docsPath)) {
    Write-Host "  [FAIL] /docs folder does not exist" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Run init-spoke.ps1 to create the Spoke documentation structure." -ForegroundColor Yellow
    exit 1
}

# Define mandatory checks
$checks = @(
    @{ Name = "00-Home/README.md";             Path = "00-home\README.md";             Mandatory = $true },
    @{ Name = "01-Functional/README.md";       Path = "01-functional\README.md";       Mandatory = $true },
    @{ Name = "02-Architecture/README.md";     Path = "02-architecture\README.md";     Mandatory = $true },
    @{ Name = "02-Architecture/adrs/README.md"; Path = "02-architecture\adrs\README.md"; Mandatory = $true },
    @{ Name = "03-Technical/README.md";        Path = "03-technical\README.md";        Mandatory = $true },
    @{ Name = "04-Security/README.md";         Path = "04-security\README.md";         Mandatory = $true },
    @{ Name = "05-Quality/README.md";          Path = "05-quality\README.md";          Mandatory = $true },
    @{ Name = "06-L2-Operations/README.md";    Path = "06-l2-operations\README.md";    Mandatory = $true },
    @{ Name = "07-L1-Support/README.md";       Path = "07-l1-support\README.md";       Mandatory = $true },
    @{ Name = "07-L1-Support/runbooks/";       Path = "07-l1-support\runbooks";        Mandatory = $true },
    @{ Name = "CHANGELOG.md (repo root)";      Path = "..\CHANGELOG.md";               Mandatory = $true },
    @{ Name = "meta.json";                     Path = "meta.json";                     Mandatory = $false }
)

# Content checks (deeper validation)
$contentChecks = @(
    @{ Name = "00-Home has '## Purpose'";          File = "00-home\README.md";             Pattern = "## Purpose";             Mandatory = $true },
    @{ Name = "00-Home has '## Stack'";            File = "00-home\README.md";             Pattern = "## Stack";               Mandatory = $true },
    @{ Name = "00-Home has '## Quickstart'";       File = "00-home\README.md";             Pattern = "## Quickstart";          Mandatory = $true },
    @{ Name = "03-Technical has env var table";    File = "03-technical\README.md";        Pattern = "Environment Variables";  Mandatory = $true },
    @{ Name = "04-Security has RBAC";              File = "04-security\README.md";         Pattern = "RBAC";                   Mandatory = $true },
    @{ Name = "06-L2 has deployment guide";        File = "06-l2-operations\README.md";    Pattern = "Deploy";                 Mandatory = $true },
    @{ Name = "06-L2 has migration procedure";     File = "06-l2-operations\README.md";    Pattern = "Migration";              Mandatory = $true },
    @{ Name = "06-L2 has rollback";                File = "06-l2-operations\README.md";    Pattern = "Rollback";               Mandatory = $true },
    @{ Name = "07-L1 has runbook index";           File = "07-l1-support\README.md";       Pattern = "Runbook";                Mandatory = $true },
    @{ Name = "07-L1 has escalation matrix";       File = "07-l1-support\README.md";       Pattern = "Escalation";             Mandatory = $true },
    @{ Name = "07-L1 has alert catalog";           File = "07-l1-support\README.md";       Pattern = "Alert";                  Mandatory = $true },
    @{ Name = "CHANGELOG has Keep a Changelog";    File = "..\CHANGELOG.md";               Pattern = "Keep a Changelog";       Mandatory = $true },
    @{ Name = "CHANGELOG has Unreleased section";  File = "..\CHANGELOG.md";               Pattern = "## \[Unreleased\]";      Mandatory = $true }
)

$passed = 0
$failed = 0
$warnings = 0
$failedItems = @()

# Run structure checks
Write-Host "=== Structure Checks ===" -ForegroundColor Cyan
foreach ($check in $checks) {
    $fullPath = Join-Path $docsPath $check.Path
    $exists = Test-Path $fullPath
    if ($exists) {
        Write-Host "  [PASS] $($check.Name)" -ForegroundColor Green
        $passed++
    } elseif ($check.Mandatory) {
        Write-Host "  [FAIL] $($check.Name)" -ForegroundColor Red
        $failed++
        $failedItems += $check.Name
    } else {
        Write-Host "  [WARN] $($check.Name) (recommended but not mandatory)" -ForegroundColor Yellow
        $warnings++
    }
}

# Run content checks
Write-Host ""
Write-Host "=== Content Checks ===" -ForegroundColor Cyan
foreach ($check in $contentChecks) {
    $fullPath = Join-Path $docsPath $check.File
    if (Test-Path $fullPath) {
        $content = Get-Content -Path $fullPath -Raw -ErrorAction SilentlyContinue
        if ($content -and ($content -match $check.Pattern)) {
            Write-Host "  [PASS] $($check.Name)" -ForegroundColor Green
            $passed++
        } elseif ($check.Mandatory) {
            Write-Host "  [FAIL] $($check.Name)" -ForegroundColor Red
            $failed++
            $failedItems += $check.Name
        } else {
            Write-Host "  [WARN] $($check.Name)" -ForegroundColor Yellow
            $warnings++
        }
    } else {
        if ($check.Mandatory) {
            Write-Host "  [FAIL] $($check.Name) (file not found)" -ForegroundColor Red
            $failed++
            $failedItems += $check.Name
        } else {
            Write-Host "  [WARN] $($check.Name) (file not found)" -ForegroundColor Yellow
            $warnings++
        }
    }
}

# Check for ADR files
Write-Host ""
Write-Host "=== ADR Checks ===" -ForegroundColor Cyan
$adrPath = Join-Path $docsPath "02-architecture\adrs"
if (Test-Path $adrPath) {
    $adrFiles = Get-ChildItem -Path $adrPath -Filter "ADR-*.md" -ErrorAction SilentlyContinue
    if ($adrFiles.Count -gt 0) {
        Write-Host "  [PASS] Found $($adrFiles.Count) ADR(s)" -ForegroundColor Green
        $passed++
        foreach ($adr in $adrFiles) {
            $adrContent = Get-Content -Path $adr.FullName -Raw
            $hasAllFields = ($adrContent -match "\*\*Status:\*\*") -and
                           ($adrContent -match "\*\*Date:\*\*") -and
                           ($adrContent -match "## Context") -and
                           ($adrContent -match "## Decision") -and
                           ($adrContent -match "## Consequences")
            if ($hasAllFields) {
                Write-Host "    [PASS] $($adr.Name) — all mandatory fields present" -ForegroundColor Green
                $passed++
            } else {
                Write-Host "    [FAIL] $($adr.Name) — missing mandatory fields" -ForegroundColor Red
                $failed++
                $failedItems += "$($adr.Name) — missing mandatory ADR fields"
            }
        }
    } else {
        Write-Host "  [WARN] No ADRs found (create one with new-adr.ps1)" -ForegroundColor Yellow
        $warnings++
    }
}

# Check for runbook files
Write-Host ""
Write-Host "=== Runbook Checks ===" -ForegroundColor Cyan
$runbookPath = Join-Path $docsPath "07-l1-support\runbooks"
if (Test-Path $runbookPath) {
    $runbookFiles = Get-ChildItem -Path $runbookPath -Filter "rb-*.md" -ErrorAction SilentlyContinue
    if ($runbookFiles.Count -gt 0) {
        Write-Host "  [PASS] Found $($runbookFiles.Count) runbook(s)" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  [WARN] No runbooks found (create runbooks for critical alerts)" -ForegroundColor Yellow
        $warnings++
    }
}

# Summary
$total = $passed + $failed + $warnings
$complianceScore = if ($total -gt 0) { [math]::Round(($passed / $total) * 100, 1) } else { 0 }

Write-Host ""
Write-Host "========================================" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
Write-Host "  COMPLIANCE REPORT" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
Write-Host "========================================" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
Write-Host "  Passed:    $passed" -ForegroundColor Green
Write-Host "  Failed:    $failed" -ForegroundColor Red
Write-Host "  Warnings:  $warnings" -ForegroundColor Yellow
Write-Host "  Score:     $complianceScore%" -ForegroundColor $(if ($complianceScore -ge 80) { "Green" } elseif ($complianceScore -ge 50) { "Yellow" } else { "Red" })
Write-Host ""

if ($failedItems.Count -gt 0) {
    Write-Host "  Failed items:" -ForegroundColor Red
    foreach ($item in $failedItems) {
        Write-Host "    - $item" -ForegroundColor Red
    }
    Write-Host ""
}

if ($failed -eq 0) {
    Write-Host "  Spoke documentation is COMPLIANT." -ForegroundColor Green
    if ($warnings -gt 0) {
        Write-Host "  There are $warnings warning(s) to address for full compliance." -ForegroundColor Yellow
    }
} else {
    Write-Host "  Spoke documentation is NON-COMPLIANT." -ForegroundColor Red
    Write-Host "  Fix $failed failed item(s) to achieve compliance." -ForegroundColor Red
}

Write-Host ""

if ($failed -gt 0) { exit 1 } else { exit 0 }

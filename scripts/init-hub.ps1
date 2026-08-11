<#
.SYNOPSIS
    Scaffolds a global Hub wiki with governance sections from templates.

.DESCRIPTION
    Creates the Hub-level documentation structure (00-Vision-Strategy,
    01-Architecture-Guidelines, 02-Service-Catalog, 03-Official-Templates)
    using the master templates from the wiki-generator-4all skill.

.PARAMETER OutputPath
    Directory where the Hub wiki will be created. Defaults to current directory.

.EXAMPLE
    .\init-hub.ps1 -OutputPath "C:\repos\org-wiki"
    Creates a Hub wiki at C:\repos\org-wiki with all governance sections.
#>

param(
    [Parameter(Mandatory = $false)]
    [string]$OutputPath = "."
)

$ErrorActionPreference = "Stop"

# Resolve skill assets path
$skillRoot = $PSScriptRoot | Split-Path -Parent
$hubTemplatesPath = Join-Path $skillRoot "assets\hub-templates"
$spokeTemplatesPath = Join-Path $skillRoot "assets\spoke-templates"

if (-not (Test-Path $hubTemplatesPath)) {
    Write-Error "Hub templates not found at: $hubTemplatesPath"
    exit 1
}

$hubPath = Join-Path $OutputPath "hub-wiki"

Write-Host ""
Write-Host "Hub Wiki Initializer" -ForegroundColor Cyan
Write-Host "  Output: $hubPath" -ForegroundColor Gray
Write-Host ""

if (Test-Path $hubPath) {
    Write-Error "Directory already exists: $hubPath"
    exit 1
}

# Create directory structure
$directories = @(
    "00-vision-strategy",
    "01-architecture-guidelines",
    "01-architecture-guidelines/adrs",
    "02-service-catalog",
    "03-official-templates",
    "03-official-templates/hub-templates",
    "03-official-templates/spoke-templates"
)

Write-Host "[1/3] Creating directory structure..." -ForegroundColor Yellow
foreach ($dir in $directories) {
    $fullPath = Join-Path $hubPath $dir
    New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
    Write-Host "  - $dir/" -ForegroundColor Gray
}

# Copy Hub templates
Write-Host "[2/3] Copying Hub templates..." -ForegroundColor Yellow
$hubTemplateFiles = Get-ChildItem -Path $hubTemplatesPath -Filter "*.md"
foreach ($file in $hubTemplateFiles) {
    $destDir = $file.BaseName -replace "^(\d+)-", '$1-'
    # Map template to directory
    $targetDir = switch -Wildcard ($file.Name) {
        "00-*" { "00-vision-strategy" }
        "01-*" { "01-architecture-guidelines" }
        "02-*" { "02-service-catalog" }
        default { "" }
    }
    if ($targetDir) {
        $destPath = Join-Path $hubPath "$targetDir\README.md"
        Copy-Item -Path $file.FullName -Destination $destPath -Force
        Write-Host "  - $targetDir/README.md (from $($file.Name))" -ForegroundColor Gray
    }
}

# Copy all templates to 03-Official-Templates
Write-Host "[3/3] Copying official templates..." -ForegroundColor Yellow

# Hub templates
$hubTemplateDest = Join-Path $hubPath "03-official-templates\hub-templates"
Get-ChildItem -Path $hubTemplatesPath -Filter "*.md" | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination $hubTemplateDest -Force
    Write-Host "  - hub-templates/$($_.Name)" -ForegroundColor Gray
}

# Spoke templates
$spokeTemplateDest = Join-Path $hubPath "03-official-templates\spoke-templates"
Get-ChildItem -Path $spokeTemplatesPath -Filter "*.md" | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination $spokeTemplateDest -Force
    Write-Host "  - spoke-templates/$($_.Name)" -ForegroundColor Gray
}

# Copy standalone templates
$standaloneTemplates = @("adr.template.md", "runbook.template.md", "env-var-matrix.template.md")
foreach ($template in $standaloneTemplates) {
    $srcPath = Join-Path $skillRoot "assets\$template"
    if (Test-Path $srcPath) {
        Copy-Item -Path $srcPath -Destination (Join-Path $hubPath "03-official-templates") -Force
        Write-Host "  - $template" -ForegroundColor Gray
    }
}

# Create Hub README
$hubReadme = @"
# Organization Wiki (Hub)

This is the Hub-level wiki for the organization. It contains cross-cutting
governance, architecture guidelines, service catalog, and official templates.

## Structure

| Section | Content |
|---------|---------|
| [00-Vision-Strategy](00-vision-strategy/) | Tech roadmap, team topologies, principles |
| [01-Architecture-Guidelines](01-architecture-guidelines/) | Approved patterns, Tech Radar, security baselines |
| [02-Service-Catalog](02-service-catalog/) | Live inventory of services and squads |
| [03-Official-Templates](03-official-templates/) | Master templates for Spoke documentation |

## Spoke Documentation

Each service repository has a `/docs` folder (Spoke) that follows the
templates in `03-Official-Templates/spoke-templates/`.

Last initialized: $(Get-Date -Format "yyyy-MM-dd")
"@
Set-Content -Path (Join-Path $hubPath "README.md") -Value $hubReadme

Write-Host ""
Write-Host "Done! Hub wiki created at: $hubPath" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Fill in 00-vision-strategy/README.md with your org's roadmap" -ForegroundColor Gray
Write-Host "  2. Fill in 01-architecture-guidelines/README.md with your patterns" -ForegroundColor Gray
Write-Host "  3. Add services to 02-service-catalog/README.md" -ForegroundColor Gray
Write-Host "  4. Customize templates in 03-official-templates/ as needed" -ForegroundColor Gray
Write-Host ""

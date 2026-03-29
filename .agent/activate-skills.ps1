# Antigravity Skill Bundle Activator
# Called by activate-skills.bat via env var AG_BUNDLES (pipe-delimited bundle names)
# or invoked directly: $env:AG_BUNDLES = "Web Wizard|Essentials"; .\activate-skills.ps1

$bundleMap = @{
    "Essentials"               = @('concise-planning','lint-and-validate','git-pushing','kaizen','systematic-debugging')
    "Web Wizard"               = @('frontend-design','react-best-practices','react-patterns','nextjs-best-practices','tailwind-patterns','form-cro','seo-audit')
    "Integration & APIs"       = @('stripe-integration','twilio-communications','hubspot-integration','plaid-fintech','algolia-search')
    "Security Engineer"        = @('ethical-hacking-methodology','burp-suite-testing','top-web-vulnerabilities','linux-privilege-escalation','cloud-penetration-testing','security-auditor','vulnerability-scanner')
    "Security Developer"       = @('api-security-best-practices','auth-implementation-patterns','backend-security-coder','frontend-security-coder','cc-skill-security-review','pci-compliance')
    "Full-Stack Developer"     = @('senior-fullstack','frontend-developer','backend-dev-guidelines','api-patterns','database-design','stripe-integration')
    "Agent Architect"          = @('agent-evaluation','langgraph','mcp-builder','prompt-engineering','ai-agents-architect','rag-engineer')
    "DevOps & Cloud"           = @('docker-expert','aws-serverless','kubernetes-architect','terraform-specialist','environment-setup-guide','deployment-procedures','bash-linux')
    "Python Pro"               = @('python-pro','python-patterns','fastapi-pro','fastapi-templates','django-pro','python-testing-patterns','async-python-patterns')
    "TypeScript & JavaScript"  = @('typescript-expert','javascript-pro','react-best-practices','nodejs-best-practices','nextjs-app-router-patterns')
    "QA & Testing"             = @('test-driven-development','systematic-debugging','browser-automation','e2e-testing-patterns','ab-test-setup','code-review-checklist','test-fixing')
}

# Resolve paths relative to this script's location (.agent\activate-skills.ps1)
$agentDir  = $PSScriptRoot
$skillsDir = Join-Path $agentDir "skills"
$backupDir = Join-Path $agentDir "private-skills"

# ── --clear mode ──────────────────────────────────────────────────────────────
if ($env:AG_CLEAR -eq "1") {
    if (Test-Path $backupDir) {
        $restored = 0
        Get-ChildItem $backupDir -Directory | ForEach-Object {
            $dest = Join-Path $skillsDir $_.Name
            if (-not (Test-Path $dest)) {
                Move-Item $_.FullName $skillsDir
                $restored++
            }
        }
        if ((Get-ChildItem $backupDir).Count -eq 0) { Remove-Item $backupDir }
        Write-Host "`n[Antigravity] Restored $restored skills. All skills are now active." -ForegroundColor Green
    } else {
        Write-Host "No backup found - nothing to restore." -ForegroundColor Yellow
    }
    return
}

# ── Read selected bundles from env var (pipe-delimited) ───────────────────────
if (-not $env:AG_BUNDLES) {
    Write-Host "Usage: set AG_BUNDLES=Bundle1|Bundle2 && powershell -File activate-skills.ps1"
    Write-Host "Bundles: $($bundleMap.Keys -join ', ')"
    return
}

$selected = $env:AG_BUNDLES -split '\|' | ForEach-Object { $_.Trim() }

# ── Collect skills to keep ────────────────────────────────────────────────────
$keep = @()
foreach ($b in $selected) {
    $match = $bundleMap.Keys | Where-Object { $_ -eq $b }
    if ($match) {
        $keep += $bundleMap[$match]
    } else {
        Write-Warning "Unknown bundle '$b'. Available: $($bundleMap.Keys -join ', ')"
    }
}
$keep = $keep | Sort-Object -Unique

if ($keep.Count -eq 0) { Write-Host "No valid bundles selected. Nothing changed."; return }

Write-Host "`n[Antigravity] Activating bundles: $($selected -join ', ')" -ForegroundColor Cyan

# ── Ensure backup dir exists ──────────────────────────────────────────────────
if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory $backupDir | Out-Null }

# ── Move non-selected skills to backup ───────────────────────────────────────
$moved = 0; $kept = 0
Get-ChildItem $skillsDir -Directory | ForEach-Object {
    if ($keep -contains $_.Name) {
        $kept++
    } else {
        $dest = Join-Path $backupDir $_.Name
        if (-not (Test-Path $dest)) {
            Move-Item $_.FullName $backupDir
            $moved++
        }
    }
}

# ── Also restore skills from backup that are now selected ─────────────────────
$restored = 0
if (Test-Path $backupDir) {
    Get-ChildItem $backupDir -Directory | ForEach-Object {
        if ($keep -contains $_.Name) {
            $dest = Join-Path $skillsDir $_.Name
            if (-not (Test-Path $dest)) {
                Move-Item $_.FullName $skillsDir
                $restored++
                $kept++
            }
        }
    }
}

Write-Host "  Active  : $kept skills" -ForegroundColor Green
Write-Host "  Moved   : $moved skills -> private-skills\" -ForegroundColor DarkGray
if ($restored -gt 0) { Write-Host "  Restored: $restored skills from backup" -ForegroundColor DarkGray }
Write-Host "`nActive skills:" -ForegroundColor Cyan
Get-ChildItem $skillsDir -Directory | Select-Object -ExpandProperty Name | Sort-Object | ForEach-Object { Write-Host "  - $_" }
Write-Host "`nTo restore all skills:  activate-skills.bat --clear`n" -ForegroundColor DarkGray

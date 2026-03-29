@echo off
REM Antigravity Skill Bundle Activator
REM Usage: activate-skills.bat [--clear] ["Bundle Name" ...]
REM Example: activate-skills.bat "Web Wizard" "Integration & APIs" "Essentials"

setlocal EnableDelayedExpansion

REM Resolve .agent directory (2 levels up from .agent\skills\scripts\)
for %%I in ("%~dp0..\..\..") do set "ROOT_DIR=%%~fI"
set "AGENT_DIR=%ROOT_DIR%\.agent"
set "SKILLS_DIR=%AGENT_DIR%\skills"
set "BACKUP_DIR=%AGENT_DIR%\private-skills"
set "TMP_PS=%TEMP%\ag_activate_%RANDOM%.ps1"

REM ── --clear: restore all skills from backup ──────────────────────────────────
if "%~1"=="--clear" (
    echo Restoring all skills from backup...
    (
        echo $s = '%SKILLS_DIR%'
        echo $b = '%BACKUP_DIR%'
        echo if ^(Test-Path $b^) {
        echo   Get-ChildItem $b -Directory ^| ForEach-Object {
        echo     $dest = Join-Path $s $_.Name
        echo     if ^(-not ^(Test-Path $dest^)^) { Move-Item $_.FullName $s; Write-Host "Restored: $^($_.Name^)" }
        echo   }
        echo   Write-Host "All skills restored."
        echo } else { Write-Host "No backup found - nothing to restore." }
    ) > "%TMP_PS%"
    powershell -ExecutionPolicy Bypass -File "%TMP_PS%"
    del "%TMP_PS%" 2>nul
    goto :end
)

if "%~1"=="" (
    echo.
    echo Usage:  activate-skills.bat [--clear] ["Bundle Name" ...]
    echo.
    echo Available bundles:
    echo   Essentials               Web Wizard           Integration ^& APIs
    echo   Security Engineer        Security Developer   Full-Stack Developer
    echo   Agent Architect          DevOps ^& Cloud       Python Pro
    echo   TypeScript ^& JavaScript  QA ^& Testing
    echo.
    echo Example:
    echo   activate-skills.bat "Web Wizard" "Integration ^& APIs" "Essentials"
    echo   activate-skills.bat --clear
    goto :end
)

REM ── Build $keep array in PowerShell script ────────────────────────────────────
(
echo $bundleMap = @{
echo   "Essentials"               = @^('concise-planning','lint-and-validate','git-pushing','kaizen','systematic-debugging'^)
echo   "Web Wizard"              = @^('frontend-design','react-best-practices','react-patterns','nextjs-best-practices','tailwind-patterns','form-cro','seo-audit'^)
echo   "Integration & APIs"      = @^('stripe-integration','twilio-communications','hubspot-integration','plaid-fintech','algolia-search'^)
echo   "Security Engineer"       = @^('ethical-hacking-methodology','burp-suite-testing','top-web-vulnerabilities','linux-privilege-escalation','cloud-penetration-testing','security-auditor','vulnerability-scanner'^)
echo   "Security Developer"      = @^('api-security-best-practices','auth-implementation-patterns','backend-security-coder','frontend-security-coder','cc-skill-security-review','pci-compliance'^)
echo   "Full-Stack Developer"    = @^('senior-fullstack','frontend-developer','backend-dev-guidelines','api-patterns','database-design','stripe-integration'^)
echo   "Agent Architect"         = @^('agent-evaluation','langgraph','mcp-builder','prompt-engineering','ai-agents-architect','rag-engineer'^)
echo   "DevOps & Cloud"          = @^('docker-expert','aws-serverless','kubernetes-architect','terraform-specialist','environment-setup-guide','deployment-procedures','bash-linux'^)
echo   "Python Pro"              = @^('python-pro','python-patterns','fastapi-pro','fastapi-templates','django-pro','python-testing-patterns','async-python-patterns'^)
echo   "TypeScript & JavaScript" = @^('typescript-expert','javascript-pro','react-best-practices','nodejs-best-practices','nextjs-app-router-patterns'^)
echo   "QA & Testing"            = @^('test-driven-development','systematic-debugging','browser-automation','e2e-testing-patterns','ab-test-setup','code-review-checklist','test-fixing'^)
echo }
) > "%TMP_PS%"

REM Append selected bundle names and main logic
set "SEL_BUNDLES="
:argloop
if "%~1"=="" goto :writelogic
set "SEL_BUNDLES=!SEL_BUNDLES!'%~1',"
shift
goto :argloop

:writelogic
REM strip trailing comma
set "SEL_BUNDLES=!SEL_BUNDLES:~0,-1!"

(
echo $selected = @^(!SEL_BUNDLES!^)
echo $keep = @^(^)
echo foreach ^($b in $selected^) {
echo   $match = $bundleMap.Keys ^| Where-Object { $_ -eq $b }
echo   if ^($match^) { $keep += $bundleMap[$match] }
echo   else { Write-Warning "Unknown bundle: '$b'" }
echo }
echo $keep = $keep ^| Sort-Object -Unique
echo $skillsDir = '%SKILLS_DIR%'
echo $backupDir = '%BACKUP_DIR%'
echo if ^(-not ^(Test-Path $backupDir^)^) { New-Item -ItemType Directory $backupDir ^| Out-Null }
echo $moved=0; $kept=0
echo Get-ChildItem $skillsDir -Directory ^| ForEach-Object {
echo   if ^($keep -contains $_.Name^) { $kept++ }
echo   else {
echo     $dest = Join-Path $backupDir $_.Name
echo     if ^(-not ^(Test-Path $dest^)^) { Move-Item $_.FullName $backupDir; $moved++ }
echo   }
echo }
echo Write-Host "`n[Antigravity] Bundle activation complete"
echo Write-Host "  Active : $kept skills"
echo Write-Host "  Moved  : $moved skills to .agent\private-skills\"
echo Write-Host "`nActive skills:"
echo Get-ChildItem $skillsDir -Directory ^| Select-Object -ExpandProperty Name ^| Sort-Object ^| ForEach-Object { Write-Host "  - $_" }
echo Write-Host "`nTo restore all: .agent\skills\scripts\activate-skills.bat --clear`n"
) >> "%TMP_PS%"

powershell -ExecutionPolicy Bypass -File "%TMP_PS%"
del "%TMP_PS%" 2>nul

:end
endlocal

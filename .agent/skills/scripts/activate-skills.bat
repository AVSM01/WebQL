@echo off
REM Antigravity Skill Bundle Activator
REM Usage: activate-skills.bat "Bundle Name" ["Bundle 2" ...]
REM        activate-skills.bat --clear
REM Examples:
REM   activate-skills.bat "Web Wizard" "Integration & APIs" "Essentials"
REM   activate-skills.bat --clear

setlocal EnableDelayedExpansion

REM Resolve .agent directory: bat lives at .agent\skills\scripts\, go up 3 dirs to project root, then into .agent
for %%I in ("%~dp0..\..\..") do set "ROOT_DIR=%%~fI"
set "PS1=%ROOT_DIR%\.agent\activate-skills.ps1"

REM ── --clear mode ──────────────────────────────────────────────────────────────
if /i "%~1"=="--clear" (
    set "AG_CLEAR=1"
    set "AG_BUNDLES="
    powershell -ExecutionPolicy Bypass -File "%PS1%"
    goto :eof
)

if "%~1"=="" (
    echo.
    echo Usage:  activate-skills.bat "Bundle Name" ["Bundle 2" ...]
    echo         activate-skills.bat --clear
    echo.
    echo Available bundles:
    echo   Essentials              Web Wizard           "Integration ^& APIs"
    echo   "Security Engineer"     "Security Developer" "Full-Stack Developer"
    echo   "Agent Architect"       "DevOps ^& Cloud"    "Python Pro"
    echo   "TypeScript ^& JavaScript"  "QA ^& Testing"
    echo.
    goto :eof
)

REM ── Collect all arguments into a pipe-delimited string ────────────────────────
REM   Quoting is safe here; & inside quotes is not interpreted by cmd
set "AG_BUNDLES=%~1"
shift
:argloop
if "%~1"=="" goto :run
set "AG_BUNDLES=!AG_BUNDLES!|%~1"
shift
goto :argloop

:run
set "AG_CLEAR="
powershell -ExecutionPolicy Bypass -File "%PS1%"

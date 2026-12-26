<#
.SYNOPSIS
    One-line remote bootstrapper for Sovereign-WinRust.
    Inspect before running: irm "https://raw.githubusercontent.com/hafizbasem/sovereign-winrust-setup/main/get.ps1" | Out-Host
.EXAMPLE
    irm "https://raw.githubusercontent.com/hafizbasem/sovereign-winrust-setup/main/get.ps1" | iex
.EXAMPLE
    $env:SOVEREIGN_ARGS = '-AuditOnly'; irm "https://raw.githubusercontent.com/hafizbasem/sovereign-winrust-setup/main/get.ps1" | iex
#>
$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'

$repoZip = 'https://github.com/hafizbasem/sovereign-winrust-setup/archive/refs/heads/main.zip'
$workDir = Join-Path $env:TEMP 'sovereign-winrust-bootstrap'
$zipPath = Join-Path $workDir 'sovereign-winrust-setup.zip'

Write-Host "`n=== Sovereign-WinRust Bootstrapper ===" -ForegroundColor Cyan
if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force -ErrorAction SilentlyContinue }
New-Item -ItemType Directory -Path $workDir -Force | Out-Null

Write-Host "Downloading latest Sovereign-WinRust suite from GitHub..." -ForegroundColor Gray
Invoke-WebRequest -Uri $repoZip -OutFile $zipPath -UseBasicParsing -TimeoutSec 60
Expand-Archive -Path $zipPath -DestinationPath $workDir -Force

$extracted = Get-ChildItem -Path $workDir -Directory | Where-Object { $_.Name -like 'sovereign-winrust-setup*' } | Select-Object -First 1
if (-not $extracted) { throw 'Failed to locate extracted sovereign-winrust-setup directory.' }

Get-ChildItem -Path $extracted.FullName -Filter '*.ps1' -Recurse | Unblock-File -ErrorAction SilentlyContinue
$entry = Join-Path $extracted.FullName 'Invoke-SovereignSetup.ps1'

if ($env:SOVEREIGN_ARGS) {
    $argList = $env:SOVEREIGN_ARGS -split '\s+'
    Write-Host "Launching with arguments: $($argList -join ' ')" -ForegroundColor Green
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry @argList
} else {
    Write-Host "`nChoose a mode:" -ForegroundColor Yellow
    Write-Host "  [1] Read-Only Forensic Audit first (recommended — makes zero changes)"
    Write-Host "  [2] Full WinRust-First 100% Pure-Rust Transformation (Default)"
    Write-Host "  [3] Full + Isolated Browser Automation Pack (Playwright MCP + Patchright + Camoufox)"
    Write-Host "  [4] Gaming-Friendly Mode (preserves Xbox & GameBar services)"
    $choice = Read-Host 'Select [1-4] (default: 1)'
    switch ($choice) {
        '2' { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry -Profile Full }
        '3' { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry -Profile Full -IncludeAutomation }
        '4' { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry -Profile Gaming }
        default { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $entry -AuditOnly }
    }
}

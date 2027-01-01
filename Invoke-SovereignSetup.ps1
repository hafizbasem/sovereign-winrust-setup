<#
.SYNOPSIS
    Master One-Command Orchestrator for Sovereign-WinRust.
    Works seamlessly for both human users and autonomous AI coding agents (Antigravity, OpenCode, Claude Code, Codex).
.EXAMPLE
    .\Invoke-SovereignSetup.ps1 -AuditOnly
.EXAMPLE
    .\Invoke-SovereignSetup.ps1 -Profile Full
.EXAMPLE
    .\Invoke-SovereignSetup.ps1 -Profile Full -IncludeAutomation
.EXAMPLE
    .\Invoke-SovereignSetup.ps1 -Profile Gaming
.EXAMPLE
    .\Invoke-SovereignSetup.ps1 -MaintenanceOnly
#>
param(
    [ValidateSet('Minimal', 'Full', 'Gaming')][string]$Profile = 'Full',
    [string]$WinRustLang = 'en',
    [ValidateSet('oxid', 'dock', 'normal', 'tiling', 'win11-dark', 'win11-light', 'ruby', 'lagoon', 'sakura', 'road', 'terminal', 'win7', 'win7-dark', 'win98', 'caelestia')]
    [string]$WinRustStyle = 'oxid',
    [switch]$AuditOnly,
    [switch]$MaintenanceOnly,
    [switch]$IncludeAutomation,
    [switch]$IncludeBlood,
    [switch]$IncludeBloodBrowser,
    [switch]$IncludeOffice,
    [switch]$IncludeZen,
    [switch]$IncludeZed,
    [switch]$UseSkim,
    [switch]$KeepRefreshRate,
    [switch]$SkipWallpaper,
    [switch]$SkipFences,
    [switch]$SkipDISM,
    [string]$HubRoot
)

$ErrorActionPreference = 'Continue'
# Automatically unblock downloaded GitHub ZIP scripts (removes Zone.Identifier MOTW)
Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -Recurse -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue
$scriptsDir = Join-Path $PSScriptRoot 'scripts'
. (Join-Path $scriptsDir '00-Common.ps1')

$ctx = Get-SovereignContext -PreferredHub $HubRoot

# Phase 0: Always run Read-Only Forensic Audit first
& (Join-Path $scriptsDir '01-Audit-Machine.ps1') -HubRoot $ctx.HubRoot

if ($AuditOnly) {
    Write-Output "`n[AuditOnly] Inspection complete. Review:"
    Write-Output "  - $(Join-Path $ctx.HubRoot 'Audit_Report.md')"
    Write-Output "  - $(Join-Path $ctx.HubRoot 'machine-profile.json')"
    exit 0
}

if ($MaintenanceOnly) {
    & (Join-Path $scriptsDir '08-Maintenance-And-Hygiene.ps1') -CleanPath -DeduplicateToolchains -UpgradeAll -HubRoot $ctx.HubRoot
    exit $LASTEXITCODE
}

# Ensure Administrator privileges (use gsudo if installed, or prompt elevation cleanly)
if (-not $ctx.IsAdmin) {
    if (-not (Get-Command gsudo -ErrorAction SilentlyContinue)) {
        Write-Output 'Installing gsudo for clean Administrator elevation...'
        winget install -e --id gerardog.gsudo --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Null
    }
    $passArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $MyInvocation.MyCommand.Path, '-Profile', $Profile, '-WinRustLang', $WinRustLang, '-WinRustStyle', $WinRustStyle, '-HubRoot', $ctx.HubRoot)
    if ($IncludeAutomation)   { $passArgs += '-IncludeAutomation' }
    if ($IncludeBlood)        { $passArgs += '-IncludeBlood' }
    if ($IncludeBloodBrowser) { $passArgs += '-IncludeBloodBrowser' }
    if ($IncludeOffice)       { $passArgs += '-IncludeOffice' }
    if ($IncludeZen)        { $passArgs += '-IncludeZen' }
    if ($IncludeZed)        { $passArgs += '-IncludeZed' }
    if ($UseSkim)           { $passArgs += '-UseSkim' }
    if ($KeepRefreshRate)   { $passArgs += '-KeepRefreshRate' }
    if ($SkipWallpaper)     { $passArgs += '-SkipWallpaper' }
    if ($SkipFences)        { $passArgs += '-SkipFences' }
    if ($SkipDISM)          { $passArgs += '-SkipDISM' }

    if (Get-Command gsudo -ErrorAction SilentlyContinue) {
        & gsudo powershell.exe @passArgs
        exit $LASTEXITCODE
    } else {
        Start-Process powershell.exe -ArgumentList $passArgs -Verb RunAs -Wait
        exit $LASTEXITCODE
    }
}

# Elevated End-to-End Execution Pipeline
& (Join-Path $scriptsDir '02-Backup-And-Safety.ps1') -HubRoot $ctx.HubRoot
& (Join-Path $scriptsDir '03-Rescue-And-Eradicate-OneDrive.ps1') -HubRoot $ctx.HubRoot

$p3Args = @{ Profile = $Profile; HubRoot = $ctx.HubRoot }
if ($SkipDISM) { $p3Args['SkipDISM'] = $true }
& (Join-Path $scriptsDir '04-Core-Repair-Debloat-AI-Purge.ps1') @p3Args

$p4Args = @{ Profile = $Profile; HubRoot = $ctx.HubRoot }
if ($IncludeAutomation)   { $p4Args['IncludeAutomation']   = $true }
if ($IncludeBlood)        { $p4Args['IncludeBlood']        = $true }
if ($IncludeBloodBrowser) { $p4Args['IncludeBloodBrowser'] = $true }
if ($IncludeOffice)       { $p4Args['IncludeOffice']       = $true }
if ($IncludeZen)        { $p4Args['IncludeZen']        = $true }
if ($IncludeZed)        { $p4Args['IncludeZed']        = $true }
if ($UseSkim)           { $p4Args['UseSkim']           = $true }
& (Join-Path $scriptsDir '05-Install-PureRust-Stack.ps1') @p4Args

& (Join-Path $scriptsDir '06-Configure-Shell-And-Verify.ps1') -HubRoot $ctx.HubRoot -WinRustLang $WinRustLang

$p6Args = @{ HubRoot = $ctx.HubRoot; WinRustStyle = $WinRustStyle }
if ($KeepRefreshRate) { $p6Args['KeepRefreshRate'] = $true }
if ($SkipWallpaper)   { $p6Args['SkipWallpaper']   = $true }
if ($SkipFences)      { $p6Args['SkipFences']      = $true }
& (Join-Path $scriptsDir '07-Desktop-Visuals-And-Display.ps1') @p6Args

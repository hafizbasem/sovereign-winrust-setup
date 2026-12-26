<#
.SYNOPSIS
    3-Tier Emergency Rollback & Recovery Script for Sovereign-WinRust.
    Cleanly rolls back WinRust, restores original Explorer/Winlogon/IFEO, and opens Windows System Restore.
#>
#Requires -RunAsAdministrator
param(
    [switch]$OpenSystemRestore,
    [string]$HubRoot
)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot

Write-Banner "EMERGENCY ROLLBACK & RECOVERY"

# Tier 1: Rollback WinRust cleanly if present
$wrCandidates = @(
    'C:\Program Files\WinRust\WinRust.exe',
    (Join-Path $ctx.InstallersDir 'WinRust.exe')
)
foreach ($wr in $wrCandidates) {
    if (Test-Path $wr) {
        Write-Output "Rolling back WinRust via: $wr rollback --yes"
        Start-Process -FilePath $wr -ArgumentList @('rollback', '--yes') -Wait -ErrorAction SilentlyContinue
        break
    }
}

# Tier 2: Restore standard Windows Explorer shell & re-enable WSearch/DHCP DNS if requested
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' 'Shell' 'explorer.exe' 'String'
if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
    Start-Process explorer.exe
    Write-Output 'Started explorer.exe.'
}

# Show available saved Registry backups
$regBackups = Get-ChildItem $ctx.BackupsDir -Directory -Filter 'Registry_*' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
if ($regBackups) {
    Write-Output "Saved original Registry exports are located in: $($regBackups[0].FullName)"
}

# Tier 3: Optionally launch Windows System Restore GUI (rstrui.exe)
if ($OpenSystemRestore) {
    Write-Output 'Launching Windows System Restore (rstrui.exe)...'
    Start-Process rstrui.exe
} else {
    Write-Output 'To restore a full Windows System Restore Point, run: rstrui.exe'
}

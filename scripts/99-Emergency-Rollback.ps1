<#
.SYNOPSIS
    3-Tier Emergency Rollback & Recovery Script for Sovereign-WinRust.
    Cleanly rolls back WinRust, restores original Explorer/Winlogon/IFEO, and opens Windows System Restore.
#>
#Requires -RunAsAdministrator
param(
    [switch]$OpenSystemRestore,
    [switch]$ResetDNS,
    [string]$HubRoot
)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot

Write-Banner "EMERGENCY ROLLBACK & RECOVERY"

# Tier 1: Stop topbar & rollback WinRust cleanly if present
Stop-Process -Name 'topbar', 'rs-shell', 'rust-explorer', 'rs-launcher' -Force -ErrorAction SilentlyContinue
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

# Tier 2: Restore standard Windows Explorer shell, remove WinRust Shell Blocker IFEO keys, re-enable Windows Search & optionally reset DNS
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' 'Shell' 'explorer.exe' 'String'
foreach ($shellExe in @('StartMenuExperienceHost.exe', 'Widgets.exe', 'WidgetService.exe', 'PhoneExperienceHost.exe')) {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$shellExe" -Name 'Debugger' -Force -ErrorAction SilentlyContinue
}
Remove-Item 'C:\ProgramData\WinRust\calm.txt', 'C:\ProgramData\WinRust\autopurge.txt' -Force -ErrorAction SilentlyContinue
Set-Service -Name WSearch -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name WSearch -ErrorAction SilentlyContinue
if ($ResetDNS) {
    Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false } | ForEach-Object {
        Set-DnsClientServerAddress -InterfaceAlias $_.Name -ResetServerAddresses -ErrorAction SilentlyContinue
        Write-Output "Reset DNS to automatic DHCP on adapter: $($_.Name)"
    }
    ipconfig /flushdns | Out-Null
}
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

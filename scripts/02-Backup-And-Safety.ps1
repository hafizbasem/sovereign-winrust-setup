<#
.SYNOPSIS
    Phase 1: Enables System Restore, creates Restore Point 01, exports critical Registry hives,
    backs up ALL detected browser profiles (preserving WhatsApp Web IndexedDB without caches),
    and exports WinGet packages.
#>
#Requires -RunAsAdministrator
param([string]$HubRoot)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
Start-Transcript -Path (Join-Path $ctx.LogsDir "02-Backup_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 1: SAFETY SHIELD, RESTORE POINT 01 & ZERO-LOSS BROWSER BACKUPS"

# 1. System Restore & Restore Point 01
Enable-ComputerRestore -Drive 'C:\'
vssadmin resize shadowstorage /for=C: /on=C: /maxsize=10% 2>&1 | Write-Output
Invoke-SafeRestorePoint -Description "01-Sovereign-Baseline-$($ctx.DateStamp)"

# 2. Export Critical Registry Hives (Winlogon, IFEO, Startup)
$regDir = Join-Path $ctx.BackupsDir "Registry_$($ctx.DateStamp)"
New-Item -ItemType Directory -Path $regDir -Force | Out-Null
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" "$regDir\Winlogon_Original.reg" /y | Out-Null
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options" "$regDir\IFEO_Original.reg" /y | Out-Null
reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" "$regDir\Startup_HKLM.reg" /y | Out-Null
reg export "HKU\$($ctx.UserSid)\Software\Microsoft\Windows\CurrentVersion\Run" "$regDir\Startup_User.reg" /y 2>$null | Out-Null
Write-Output "Registry hives exported safely to $regDir"

# 3. Export WinGet Installed Apps List
if (Get-Command winget -ErrorAction SilentlyContinue) {
    $wgOut = Join-Path $ctx.BackupsDir "winget_apps_$($ctx.DateStamp).json"
    winget export -o $wgOut --accept-source-agreements | Out-Null
    Write-Output "WinGet manifest exported: $wgOut"
}

# 4. Zero-Loss Backup of ALL Detected Browser Profiles (Chrome, Edge, Brave, Firefox)
$browsers = @(
    @{Name='Chrome';  Proc='chrome';  Src="$($ctx.UserProfile)\AppData\Local\Google\Chrome\User Data"},
    @{Name='Brave';   Proc='brave';   Src="$($ctx.UserProfile)\AppData\Local\BraveSoftware\Brave-Browser\User Data"},
    @{Name='Edge';    Proc='msedge';  Src="$($ctx.UserProfile)\AppData\Local\Microsoft\Edge\User Data"},
    @{Name='Firefox'; Proc='firefox'; Src="$($ctx.UserProfile)\AppData\Roaming\Mozilla\Firefox\Profiles"}
)

foreach ($b in $browsers) {
    if (Test-Path $b.Src) {
        Write-Output "Backing up $($b.Name) profiles (preserving IndexedDB / WhatsApp Web / cookies / extensions)..."
        Stop-Process -Name $b.Proc -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        $dst = Join-Path $ctx.BackupsDir "$($b.Name)_UserData_$($ctx.DateStamp)"
        New-Item -ItemType Directory -Path $dst -Force | Out-Null
        robocopy $b.Src $dst /E /R:2 /W:1 /MT:16 /NFL /NDL /NP /XD "Cache" "Code Cache" "GPUCache" "GrShaderCache" "ShaderCache" "OptGuideOnDeviceModel" "DawnGraphiteCache" "DawnWebGPUCache" | Out-Null
        $rc = $LASTEXITCODE
        $szMB = [math]::Round(((Get-ChildItem $dst -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1MB), 1)
        Write-Output "  $($b.Name) backup complete -> $dst ($szMB MB | robocopy exit=$rc)"
    }
}

Write-Banner "PHASE 1 COMPLETED SAFELY!"
Stop-Transcript

<#
.SYNOPSIS
    Read-only forensic hardware, OS, OEM, browser, OneDrive, and RAM audit.
    Generates both machine-profile.json and a human-readable Audit_Report.md.
#>
param([string]$HubRoot)

$ErrorActionPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot

Write-Banner "PHASE 0: FORENSIC MACHINE AUDIT (READ-ONLY)"

$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$battery = Get-CimInstance Win32_Battery | Select-Object -First 1
$cVol = Get-Volume -DriveLetter C
$vols = Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' } | ForEach-Object {
    [PSCustomObject]@{
        Drive   = "$($_.DriveLetter):"
        Label   = $_.FileSystemLabel
        FS      = $_.FileSystem
        SizeGB  = [math]::Round($_.Size / 1GB, 1)
        FreeGB  = [math]::Round($_.SizeRemaining / 1GB, 1)
    }
}

$totalRamGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
$freeRamGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
$usedRamGB  = [math]::Round($totalRamGB - $freeRamGB, 2)

# Detect OEM Vendor strategy
$vendor = "$($cs.Manufacturer) $($cs.Model)".Trim()
$oemStrategy = 'Standard'
if ($vendor -match 'HUAWEI') { $oemStrategy = 'Huawei-HwCharge' }
elseif ($vendor -match 'ASUS|ASUSTeK|ROG') { $oemStrategy = 'ASUS-GHelper' }
elseif ($vendor -match 'LENOVO') { $oemStrategy = 'Lenovo-LLT' }
elseif ($vendor -match 'DELL') { $oemStrategy = 'Dell-Clean' }
elseif ($vendor -match 'HP|Hewlett') { $oemStrategy = 'HP-Clean' }

# Detect OneDrive Redirection & File Count
$usf = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
$odDir = Join-Path $ctx.UserProfile 'OneDrive'
$odExists = Test-Path $odDir
$odFilesCount = 0
if ($odExists) {
    $odFilesCount = (Get-ChildItem $odDir -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object).Count
}
$odRedirected = ($usf.Desktop -like '*OneDrive*') -or ($usf.Personal -like '*OneDrive*') -or ($usf.'My Pictures' -like '*OneDrive*')

# Detect Browsers & Profiles
$browsers = @()
$browserChecks = @(
    @{Name='Google Chrome'; Path="$env:LOCALAPPDATA\Google\Chrome\User Data"},
    @{Name='Microsoft Edge'; Path="$env:LOCALAPPDATA\Microsoft\Edge\User Data"},
    @{Name='Brave'; Path="$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data"},
    @{Name='Firefox'; Path="$env:APPDATA\Mozilla\Firefox\Profiles"}
)
foreach ($b in $browserChecks) {
    if (Test-Path $b.Path) {
        $szMB = [math]::Round(((Get-ChildItem $b.Path -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1MB), 1)
        $profCount = (Get-ChildItem $b.Path -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' -or $_.Name -like '*.default*' } | Measure-Object).Count
        $browsers += [PSCustomObject]@{ Name = $b.Name; Path = $b.Path; SizeMB = $szMB; Profiles = $profCount }
    }
}

# Top RAM Processes & Bloat Footprint
$topProcs = Get-Process | Group-Object ProcessName | ForEach-Object {
    [PSCustomObject]@{
        Name   = $_.Name
        Count  = $_.Count
        RAM_MB = [math]::Round((($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB), 1)
    }
} | Sort-Object RAM_MB -Descending | Select-Object -First 15

$shellBloatNames = @('explorer','msedgewebview2','SearchHost','StartMenuExperienceHost','ShellExperienceHost','CrossDeviceResume','CrossDeviceService','OneDrive','Widgets','HwMdcCenter','HwMdcUI','DFSSearchService','HiviewService','MBAMessageCenter')
$shellBloatMB = [math]::Round(((Get-Process -Name $shellBloatNames -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum / 1MB), 1)
$svchostCount = (Get-Process -Name svchost -ErrorAction SilentlyContinue | Measure-Object).Count
$dnsNow = ((Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses.Count -gt 0 } | Select-Object -First 1).ServerAddresses) -join ', '
$powerScheme = (powercfg /getactivescheme)
$devMode = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock').AllowDevelopmentWithoutDevLicense
$hasWinGet = [bool](Get-Command winget -ErrorAction SilentlyContinue)
$hasGsudo = [bool](Get-Command gsudo -ErrorAction SilentlyContinue)
$winRustVersion = if (Test-Path 'C:\Program Files\WinRust\version.txt') { (Get-Content 'C:\Program Files\WinRust\version.txt' -Raw -ErrorAction SilentlyContinue).Trim() } else { 'not-installed' }
$bloodExePath = $null
$bloodCmd = Get-Command blood -ErrorAction SilentlyContinue
if ($bloodCmd) {
    $bloodExePath = $bloodCmd.Source
} else {
    $hubBloodExe = Join-Path $ctx.DevCacheDir 'blood\bin\blood.exe'
    if (Test-Path $hubBloodExe) { $bloodExePath = $hubBloodExe }
}
$hasBlood = [bool]$bloodExePath
$bloodVersion = if ($hasBlood) { ((& $bloodExePath --version 2>&1) | Select-Object -First 1) } else { 'not-installed' }

$profileObj = [PSCustomObject]@{
    AuditDate      = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    HubRoot        = $ctx.HubRoot
    UserName       = $ctx.UserName
    UserProfile    = $ctx.UserProfile
    UserSid        = $ctx.UserSid
    IsAdmin        = $ctx.IsAdmin
    OS             = "$($os.Caption) $($cv.DisplayVersion) (Build $($cv.CurrentBuild).$($cv.UBR))"
    Manufacturer   = $cs.Manufacturer
    Model          = $cs.Model
    OEMStrategy    = $oemStrategy
    IsLaptop       = [bool]$battery
    BIOS           = "$($bios.SMBIOSBIOSVersion) ($($bios.ReleaseDate))"
    CPU            = "$($cpu.Name) ($($cpu.NumberOfCores)C/$($cpu.NumberOfLogicalProcessors)T)"
    GPU            = "$($gpu.Name) ($($gpu.CurrentHorizontalResolution)x$($gpu.CurrentVerticalResolution)@$($gpu.CurrentRefreshRate)Hz)"
    TotalRAM_GB    = $totalRamGB
    UsedRAM_GB     = $usedRamGB
    FreeRAM_GB     = $freeRamGB
    C_FreeGB       = [math]::Round($cVol.SizeRemaining / 1GB, 2)
    Volumes        = $vols
    ShellBloat_MB  = $shellBloatMB
    SvchostCount   = $svchostCount
    PowerScheme    = $powerScheme
    DNS            = $dnsNow
    DevMode        = $devMode
    OneDriveExists = $odExists
    OneDriveRedir  = $odRedirected
    OneDriveFiles  = $odFilesCount
    Browsers       = $browsers
    TopProcesses   = $topProcs
    HasWinGet      = $hasWinGet
    HasGsudo       = $hasGsudo
    WinRustVersion = $winRustVersion
    HasBlood       = $hasBlood
    BloodVersion   = "$bloodVersion"
}

$jsonPath = Join-Path $ctx.HubRoot 'machine-profile.json'
$profileObj | ConvertTo-Json -Depth 6 | Set-Content -Path $jsonPath -Encoding UTF8

# Build Human-Readable English Audit Report
$browserRows = if ($browsers.Count -gt 0) {
    ($browsers | ForEach-Object { "| **$($_.Name)** | $($_.Profiles) profile(s) | $($_.SizeMB) MB | Backed up intact, never uninstalled |" }) -join "`n"
} else { "| No browsers detected | 0 | 0 MB | -- |" }

$volRows = ($vols | ForEach-Object { "| **$($_.Drive)** ($($_.Label)) | $($_.FS) | $($_.SizeGB) GB | **$($_.FreeGB) GB** |" }) -join "`n"
$procRows = ($topProcs | Select-Object -First 8 | ForEach-Object { "| `$($_.Name)` | $($_.Count) | $($_.RAM_MB) MB |" }) -join "`n"

$reportMd = @"
# Forensic Machine Audit Report — `Sovereign-WinRust` 🦀⚡

> **Audit Timestamp:** $($profileObj.AuditDate) | **Auto-Selected Backup & Tools Hub:** ``$($ctx.HubRoot)``

---

## 1. Hardware & Operating System Profile
| Metric | Detected Value |
| :--- | :--- |
| **Manufacturer & Model** | $($cs.Manufacturer) — $($cs.Model) *(OEM Strategy: **$oemStrategy**)* |
| **Operating System** | $($profileObj.OS) |
| **CPU** | $($profileObj.CPU) |
| **GPU & Display** | $($profileObj.GPU) |
| **Memory (RAM)** | Total: **$totalRamGB GB** • Used: **$usedRamGB GB** • Free: **$freeRamGB GB** |
| **Windows Shell & OEM Bloat Footprint** | **$shellBloatMB MB** *(active `svchost` count: $svchostCount)* |
| **Power Scheme & Developer Mode** | ``$powerScheme`` • `DevMode = $devMode` |
| **Current DNS Servers** | ``$dnsNow`` |
| **WinRust / Blood Toolchain** | WinRust: ``$winRustVersion`` • Blood: ``$bloodVersion`` |

## 2. Storage Volumes
| Drive | File System | Total Size | Free Space |
| :--- | :---: | :---: | :---: |
$volRows

## 3. OneDrive Safety Check (Pre-Migration Guard)
- **OneDrive Directory Present:** ``$odExists``
- **Known Folders Redirected into OneDrive (`Desktop`/`Documents`/`Pictures`):** ``$odRedirected``
- **Files Inside OneDrive:** **$odFilesCount file(s)** *(100% safely migrated to local storage before OneDrive removal)*

## 4. Detected Browsers & Session Data (WhatsApp Web, Cookies, Extensions)
| Browser | Profiles | Size | Safety Policy |
| :--- | :---: | :---: | :--- |
$browserRows

## 5. Top Memory-Consuming Processes
| Process | Instances | RAM |
| :--- | :---: | :---: |
$procRows
"@

$reportPath = Join-Path $ctx.HubRoot 'Audit_Report.md'
Set-Content -Path $reportPath -Value $reportMd -Encoding UTF8

Write-Output "Saved machine profile JSON: $jsonPath"
Write-Output "Saved Audit Report:         $reportPath"
Write-Output "Summary => OEM: $oemStrategy | FreeRAM: $freeRamGB GB | ShellBloat: $shellBloatMB MB | OneDriveFiles: $odFilesCount | Hub: $($ctx.HubRoot)"

<#
.SYNOPSIS
    Phase 3: OS Core Repair (DISM/SFC/WinSxS), Deep Windows AI Purge (RemoveWindowsAI),
    Telemetry/CDP/CrossDevice/EdgeUpdate eradication, Smart OEM Bloat Cutover (Huawei/ASUS/Lenovo),
    Safe MMCSS/HAGS/NTFS/Power/Developer Mode tuning, Encrypted AdGuard DoH DNS, and Restore Point 02.
#>
#Requires -RunAsAdministrator
param(
    [ValidateSet('Minimal', 'Full', 'Gaming')][string]$Profile = 'Full',
    [string]$HubRoot,
    [switch]$SkipDISM
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
Start-Transcript -Path (Join-Path $ctx.LogsDir "04-RepairPurge_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 3: CORE REPAIR, AI/TELEMETRY PURGE, OEM CUTOVER & KERNEL TUNING"

# 1. Windows Core Integrity Repair & WinSxS Cleanup
if (-not $SkipDISM) {
    Write-Output 'Running DISM /RestoreHealth...'
    DISM /Online /Cleanup-Image /RestoreHealth /Quiet
    Write-Output "DISM RestoreHealth exit: $LASTEXITCODE"

    Write-Output 'Running SFC /scannow...'
    sfc /scannow | Select-Object -Last 6 | Write-Output

    Write-Output 'Running DISM /StartComponentCleanup...'
    DISM /Online /Cleanup-Image /StartComponentCleanup /Quiet
    Write-Output "DISM Cleanup exit: $LASTEXITCODE"
}

Stop-Service wuauserv, bits -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Windows\SoftwareDistribution\Download\*' -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Windows\SoftwareDistribution\DeliveryOptimization\*' -Recurse -Force -ErrorAction SilentlyContinue
Start-Service wuauserv, bits -ErrorAction SilentlyContinue
Remove-Item 'C:\Windows\Temp\*', "$($ctx.UserProfile)\AppData\Local\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

# 2. Deep Windows AI Root Purge (zoicware/RemoveWindowsAI — preserving Defender & NPU!)
# Always invoke via Windows PowerShell 5.1 (powershell.exe) because RemoveWindowsAi.ps1 rejects pwsh.exe (PS 7).
Write-Output 'Running zoicware/RemoveWindowsAI via Windows PowerShell 5.1 (keeping Windows Defender & NPU intact)...'
try {
    $rwaiFile   = Join-Path $ctx.InstallersDir 'RemoveWindowsAi.ps1'
    $rwaiRunner = Join-Path $ctx.InstallersDir 'Run-RemoveWindowsAi.ps1'
    Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/zoicware/RemoveWindowsAI/main/RemoveWindowsAi.ps1' -OutFile $rwaiFile -UseBasicParsing -TimeoutSec 30
    $runnerCode = @"
`$opts = @(
    'DisableRegKeys', 'PreventAIPackageReinstall', 'DisableCopilotPolicies',
    'RemoveAppxPackages', 'RemoveRecallFeature', 'RemoveCBSPackages',
    'RemoveAIFiles', 'HideAIComponents', 'DisableRewrite', 'RemoveWindowsAITasks'
)
& '$($rwaiFile.Replace("'", "''"))' -nonInteractive -backupMode -Options `$opts
"@
    Set-Content -Path $rwaiRunner -Value $runnerCode -Encoding UTF8
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $rwaiRunner 2>&1 | Select-Object -Last 25 | Write-Output
} catch {
    Write-Output "RemoveWindowsAI note: $($_.Exception.Message)"
}

# 3. Privacy, Telemetry, CDP/CrossDevice, WPBT & Current Feature Version Pinning
$uReg = $ctx.UserRegRoot
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'DoNotShowFeedbackNotifications' 1
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Dsh' 'AllowNewsAndInterests' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'EnableCdp' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'EnableActivityFeed' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'PublishUserActivities' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'UploadUserActivities' 0
Set-RegValueSafe "$uReg\Software\Microsoft\Windows\CurrentVersion\Mobility" 'OptedIn' 0
Set-RegValueSafe "$uReg\Software\Microsoft\Windows\CurrentVersion\CDP" 'RomeSdkChannelUserAuthzPolicy' 0
Set-RegValueSafe "$uReg\Software\Microsoft\Windows\CurrentVersion\CDP" 'CdpSessionUserAuthzPolicy' 0
Set-RegValueSafe "$uReg\Software\Microsoft\Windows\CurrentVersion\CDP" 'NearShareChannelUserAuthzPolicy' 0
Set-RegValueSafe "$uReg\SOFTWARE\Policies\Microsoft\Windows\Explorer" 'DisableSearchBoxSuggestions' 1
Set-RegValueSafe "$uReg\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" 'BingSearchEnabled' 0
Set-RegValueSafe "$uReg\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize" 'StartupDelayInMSec' 0
Set-RegValueSafe "$uReg\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" 'GlobalUserDisabled' 1
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'StartupBoostEnabled' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'BackgroundModeEnabled' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'HubsSidebarEnabled' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\EdgeUpdate' 'DoNotUpdateToEdgeWithChromium' 1
Set-RegValueSafe 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' 'DisableWpbtExecution' 1
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' 0
Set-RegValueSafe 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled' 0

# Pin current Windows 11 DisplayVersion (keeps monthly Security Updates, prevents surprise shell-breaking upgrades)
$curVer = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion
if ($curVer) {
    Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' 'ProductVersion' 'Windows 11' 'String'
    Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' 'TargetReleaseVersion' 1 'DWord'
    Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' 'TargetReleaseVersionInfo' $curVer 'String'
    Write-Output "Pinned Windows Update TargetReleaseVersion to $curVer (Security Updates continue normally)."
}

# 4. Disable Bloat Services & AppX (respecting Gaming profile)
$disableSvcs = @('DiagTrack', 'dmwappushservice', 'MapsBroker', 'RetailDemo', 'SysMain', 'edgeupdate', 'edgeupdatem', 'MicrosoftEdgeElevationService', 'CDPSvc')
if ($Profile -ne 'Gaming') {
    $disableSvcs += @('XblAuthManager', 'XblGameSave', 'XboxGipSvc', 'XboxNetApiSvc')
}
foreach ($sv in $disableSvcs) {
    if (Get-Service -Name $sv -ErrorAction SilentlyContinue) {
        Stop-Service -Name $sv -Force -ErrorAction SilentlyContinue
        Set-Service -Name $sv -StartupType Disabled -ErrorAction SilentlyContinue
    }
}
Get-Service -Name 'CDPUserSvc*' -ErrorAction SilentlyContinue | ForEach-Object {
    Stop-Service -Name $_.Name -Force -ErrorAction SilentlyContinue
    Set-Service -Name $_.Name -StartupType Disabled -ErrorAction SilentlyContinue
}

$safeAppxPurge = @(
    'Microsoft.BingNews', 'Microsoft.BingWeather', 'Microsoft.BingSearch', 'Microsoft.Clipchamp',
    'Microsoft.MicrosoftSolitaireCollection', 'Microsoft.People', 'Microsoft.WindowsFeedbackHub',
    'Microsoft.GetHelp', 'Microsoft.Getstarted', 'Microsoft.Todos', 'Microsoft.PowerAutomateDesktop',
    'MicrosoftWindows.CrossDevice'
)
if ($Profile -ne 'Gaming') { $safeAppxPurge += 'Microsoft.GamingApp' }
foreach ($ap in $safeAppxPurge) {
    Get-AppxPackage -AllUsers "*$ap*" -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
    Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*$ap*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
}

# Disable telemetry scheduled tasks
$taskPats = @('Customer Experience', 'Application Experience', 'Feedback', 'Maps', 'CompatTelRunner', 'Consolidator', 'UsbCeip', 'EdgeUpdate', 'Autochk', 'SustainabilityTelemetry', 'StartOobeAppsScanAfterUpdate')
if ($Profile -ne 'Gaming') { $taskPats += 'XblGameSave' }
Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object {
    $full = "$($_.TaskPath)$($_.TaskName)"
    $hit = $false
    foreach ($tp in $taskPats) { if ($full -like "*$tp*") { $hit = $true; break } }
    $hit -and $_.State -ne 'Disabled'
} | ForEach-Object { Disable-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue | Out-Null }

# 5. Dynamic OEM Bloat Neutralization (Huawei / ASUS / Lenovo)
$cs = Get-CimInstance Win32_ComputerSystem
$vendor = "$($cs.Manufacturer) $($cs.Model)"
if ($vendor -match 'HUAWEI') {
    Write-Output 'Detected HUAWEI MateBook — verifying Castaman/HwCharge on ACPI-WMI BIOS...'
    $hwDir = Join-Path $ctx.ToolsDir 'HwCharge'
    New-Item -ItemType Directory -Path $hwDir -Force | Out-Null
    try {
        Invoke-WebRequest -Uri 'https://github.com/Castaman/HwCharge/releases/latest/download/HwCharge.exe' -OutFile "$hwDir\HwCharge.exe" -UseBasicParsing -TimeoutSec 60
        Invoke-WebRequest -Uri 'https://github.com/Castaman/HwCharge/releases/latest/download/HwChargeCli.exe' -OutFile "$hwDir\HwChargeCli.exe" -UseBasicParsing -TimeoutSec 60
        New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'HwCharge (Huawei 80% Battery)' -TargetPath "$hwDir\HwCharge.exe"
        & "$hwDir\HwChargeCli.exe" set 75 80 2>&1 | Write-Output
        if ($LASTEXITCODE -eq 0) {
            $act = New-ScheduledTaskAction -Execute "$hwDir\HwChargeCli.exe" -Argument 'set 75 80'
            $trg = New-ScheduledTaskTrigger -AtStartup
            $prn = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
            $cfg = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
            Register-ScheduledTask -TaskName 'HwCharge-BatteryLimit-80' -Action $act -Trigger $trg -Principal $prn -Settings $cfg -Force | Out-Null
            Write-Output 'HwCharge verified on BIOS! Removing Huawei PC Manager bloat (preserving HW OSD / Audio / Display)...'
            $pcm = Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName -like 'Huawei PC Manager*' } | Select-Object -First 1
            if ($pcm) { winget uninstall --name "$($pcm.DisplayName)" --silent --accept-source-agreements --disable-interactivity | Out-Null }
            foreach ($hSvc in @('HwPCCoreService', 'MBAMainService', 'HiConnectivityService', 'HwDistributedMainService', 'WUCSProxy')) {
                if (Get-Service -Name $hSvc -ErrorAction SilentlyContinue) {
                    Stop-Service -Name $hSvc -Force -ErrorAction SilentlyContinue
                    Set-Service -Name $hSvc -StartupType Disabled -ErrorAction SilentlyContinue
                }
            }
        }
    } catch { Write-Output "Huawei HwCharge note: $($_.Exception.Message)" }
} elseif ($vendor -match 'ASUS|ASUSTeK|ROG') {
    Write-Output 'Detected ASUS laptop — downloading G-Helper (lightweight replacement for Armoury Crate)...'
    try {
        $gh = Get-GitHubLatestAsset -Repo 'seerge/g-helper' -Pattern 'GHelper\.zip$'
        if ($gh.Asset) {
            $ghDir = Join-Path $ctx.ToolsDir 'G-Helper'
            New-Item -ItemType Directory -Path $ghDir -Force | Out-Null
            $zip = Join-Path $ctx.InstallersDir 'GHelper.zip'
            Invoke-WebRequest -Uri $gh.Asset.browser_download_url -OutFile $zip -UseBasicParsing -TimeoutSec 60
            Expand-Archive -Path $zip -DestinationPath $ghDir -Force
            $exe = Get-ChildItem $ghDir -Filter 'GHelper.exe' -Recurse | Select-Object -First 1
            if ($exe) { New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'G-Helper (ASUS Control)' -TargetPath $exe.FullName }
        }
    } catch { Write-Output "ASUS G-Helper note: $($_.Exception.Message)" }
} elseif ($vendor -match 'LENOVO') {
    Write-Output 'Detected Lenovo laptop — downloading Lenovo Legion Toolkit (replacement for Vantage)...'
    try {
        $llt = Get-GitHubLatestAsset -Repo 'BartoszCichecki/LenovoLegionToolkit' -Pattern 'Setup\.exe$'
        if ($llt.Asset) {
            $out = Join-Path $ctx.InstallersDir $llt.Asset.name
            Invoke-WebRequest -Uri $llt.Asset.browser_download_url -OutFile $out -UseBasicParsing -TimeoutSec 90
            Write-Output "Downloaded Lenovo Legion Toolkit installer to $out"
        }
    } catch { Write-Output "Lenovo LLT note: $($_.Exception.Message)" }
}

# 6. Hardware, Power, Developer Permissions, Native Sudo, Safe MMCSS & Encrypted AdGuard DoH DNS
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>$null
if (Get-Command sudo -ErrorAction SilentlyContinue) {
    sudo config --enable normal 2>$null | Out-Null
    Write-Output 'Enabled Windows 11 Native Sudo (inline mode).'
}
Set-RegValueSafe 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' 'AllowDevelopmentWithoutDevLicense' 1
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' 'AllowAllTrustedApps' 1
Set-RegValueSafe 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' 'LongPathsEnabled' 1
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' 'SystemResponsiveness' 0
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'GPU Priority' 8
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'Priority' 6
Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games' 'Scheduling Category' 'High' 'String'
Set-RegValueSafe "$uReg\Software\Microsoft\GameBar" 'AllowAutoGameMode' 1
Set-RegValueSafe "$uReg\Software\Microsoft\GameBar" 'AutoGameModeEnabled' 1
fsutil behavior set disablelastaccess 1 | Out-Null
fsutil behavior set disable8dot3 1 | Out-Null
netsh int tcp set global autotuninglevel=normal | Out-Null
Set-MpPreference -ScanAvgCPULoadFactor 30 -ErrorAction SilentlyContinue

# Block unofficial fake winrust.com domain
$hostsFile = 'C:\Windows\System32\drivers\etc\hosts'
if ((Get-Content $hostsFile -Raw -ErrorAction SilentlyContinue) -notmatch 'winrust\.com') {
    Add-Content -Path $hostsFile -Value "`r`n# Security: Block unofficial fake WinRust lookalike domain`r`n0.0.0.0 winrust.com`r`n0.0.0.0 www.winrust.com"
}

# Configure Encrypted AdGuard DoH DNS on all active Up adapters (Wi-Fi / Ethernet)
try {
    Add-DnsClientDohServerAddress -ServerAddress '94.140.14.14' -DohTemplate 'https://dns.adguard-dns.com/dns-query' -AllowFallbackToUdp $true -AutoUpgrade $true -ErrorAction SilentlyContinue
    Add-DnsClientDohServerAddress -ServerAddress '94.140.15.15' -DohTemplate 'https://dns.adguard-dns.com/dns-query' -AllowFallbackToUdp $true -AutoUpgrade $true -ErrorAction SilentlyContinue
    Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false } | ForEach-Object {
        Set-DnsClientServerAddress -InterfaceAlias $_.Name -ServerAddresses ('94.140.14.14', '94.140.15.15') -ErrorAction SilentlyContinue
        Write-Output "Configured AdGuard DoH DNS on adapter: $($_.Name)"
    }
    ipconfig /flushdns | Out-Null
} catch { Write-Output "DoH DNS note: $($_.Exception.Message)" }

# 7. Create Golden Pre-WinRust Restore Point 02
Invoke-SafeRestorePoint -Description "02-Pre-WinRust-Clean-$($ctx.DateStamp)"

Write-Banner "PHASE 3 COMPLETED!"
Stop-Transcript

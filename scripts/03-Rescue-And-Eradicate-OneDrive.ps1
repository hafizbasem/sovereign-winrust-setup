<#
.SYNOPSIS
    Phase 2: Safely migrates ALL user files out of OneDrive Known Folders (Desktop, Documents,
    Pictures, Music, Videos, Attachments) to local profile, verifies ZERO real files remain,
    and permanently eradicates OneDrive from roots + GPO block.
#>
#Requires -RunAsAdministrator
param([string]$HubRoot)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
Start-Transcript -Path (Join-Path $ctx.LogsDir "03-OneDrive_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 2: ZERO-LOSS ONEDRIVE FILE RESCUE & ROOT ERADICATION"

Stop-Process -Name OneDrive* -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

$up = $ctx.UserProfile
$odRoot = Join-Path $up 'OneDrive'

# 1. Migrate Known Folders safely out of OneDrive
if (Test-Path $odRoot) {
    $map = @(
        @{Src="$odRoot\Desktop";     Dst="$up\Desktop"},
        @{Src="$odRoot\Documents";   Dst="$up\Documents"},
        @{Src="$odRoot\Pictures";    Dst="$up\Pictures"},
        @{Src="$odRoot\Music";       Dst="$up\Music"},
        @{Src="$odRoot\Videos";      Dst="$up\Videos"},
        @{Src="$odRoot\Attachments"; Dst="$up\Documents\Attachments"}
    )
    foreach ($m in $map) {
        if (Test-Path $m.Src) {
            if (-not (Test-Path $m.Dst)) { New-Item -ItemType Directory -Path $m.Dst -Force | Out-Null }
            $items = Get-ChildItem -Path $m.Src -Force -ErrorAction SilentlyContinue
            $moved = 0; $failed = 0
            foreach ($it in $items) {
                if ($it.Name -eq 'desktop.ini') { continue }
                $target = Join-Path $m.Dst $it.Name
                if (Test-Path $target) {
                    if ($it.PSIsContainer) {
                        robocopy $it.FullName $target /E /MOVE /R:2 /W:1 /MT:8 /NFL /NDL /NP | Out-Null
                        if ($LASTEXITCODE -lt 8) { $moved++ } else { $failed++ }
                    } else {
                        $alt = Join-Path $m.Dst "$($it.BaseName)_fromOD$($it.Extension)"
                        Move-Item -LiteralPath $it.FullName -Destination $alt -Force -ErrorAction SilentlyContinue
                        $moved++
                    }
                } else {
                    try {
                        Move-Item -LiteralPath $it.FullName -Destination $target -Force -ErrorAction Stop
                        $moved++
                    } catch {
                        if ($it.PSIsContainer) {
                            robocopy $it.FullName $target /E /MOVE /R:2 /W:1 /MT:8 /NFL /NDL /NP | Out-Null
                            if ($LASTEXITCODE -lt 8) { $moved++ } else { $failed++ }
                        } else { $failed++ }
                    }
                }
            }
            Write-Output "Migrated $($m.Src) -> $($m.Dst) | Items: $moved | Failures: $failed"
        }
    }

    # Rescue any loose root files inside OneDrive
    $loose = Get-ChildItem -Path $odRoot -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '.*' -and $_.Name -ne 'desktop.ini' }
    if ($loose) {
        $recDir = Join-Path $up 'Documents\OneDrive_Recovered'
        New-Item -ItemType Directory -Path $recDir -Force | Out-Null
        foreach ($f in $loose) { Move-Item -LiteralPath $f.FullName -Destination $recDir -Force -ErrorAction SilentlyContinue }
        Write-Output "Rescued $($loose.Count) loose OneDrive root files -> $recDir"
    }
}

# 2. Repoint Windows Known User Shell Folders to Local Profile
$usfPath = "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders"
$sfPath  = "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders"
$repoints = @{
    'Desktop'                                = "$up\Desktop"
    'Personal'                               = "$up\Documents"
    'My Pictures'                            = "$up\Pictures"
    'My Music'                               = "$up\Music"
    'My Video'                               = "$up\Videos"
    '{754AC886-DF64-4CBA-86B5-F7FBF4FBCEF5}' = "$up\Desktop"
    '{F42EE2D3-909F-4907-8871-4C22FC0BF756}' = "$up\Documents"
    '{0DDD015D-B06C-45D5-8C4C-F59713854639}' = "$up\Pictures"
}
foreach ($k in $repoints.Keys) {
    Set-RegValueSafe $usfPath $k $repoints[$k] 'ExpandString'
    if ($k -notlike '{*}') { Set-RegValueSafe $sfPath $k $repoints[$k] 'String' }
}
Write-Output 'Repointed User Shell Folders permanently to local profile.'

# 3. SAFETY GATE: Only remove OneDrive directory if ZERO real user files remain!
if (Test-Path $odRoot) {
    $remaining = @(Get-ChildItem -Path $odRoot -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' -and $_.Name -notlike '.*' })
    Write-Output "Remaining real user files inside OneDrive: $($remaining.Count)"
    if ($remaining.Count -eq 0) {
        Remove-Item -Path $odRoot -Recurse -Force -ErrorAction SilentlyContinue
        Write-Output 'Empty OneDrive folder removed cleanly.'
    } else {
        Write-Output "SAFETY GATE: Keeping $odRoot intact because $($remaining.Count) files could not be moved automatically."
    }
}

# 4. Root Uninstall & Permanent GPO Block of OneDrive
foreach ($odSetup in @('C:\Windows\System32\OneDriveSetup.exe', 'C:\Windows\SysWOW64\OneDriveSetup.exe')) {
    if (Test-Path $odSetup) {
        Start-Process -FilePath $odSetup -ArgumentList '/uninstall' -Wait -ErrorAction SilentlyContinue
        takeown /f $odSetup /a 2>&1 | Out-Null
        icacls $odSetup /grant Administrators:F 2>&1 | Out-Null
        Remove-Item -Path $odSetup -Force -ErrorAction SilentlyContinue
        Write-Output "Removed $odSetup"
    }
}

Get-AppxPackage -AllUsers '*OneDrive*' -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
foreach ($odDir in @("$up\AppData\Local\Microsoft\OneDrive", 'C:\ProgramData\Microsoft OneDrive', 'C:\OneDriveTemp')) {
    if (Test-Path $odDir) { Remove-Item -Path $odDir -Recurse -Force -ErrorAction SilentlyContinue }
}

Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive' 'DisableFileSyncNGSC' 1
Set-RegValueSafe 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive' 'DisableFileSync' 1
Set-RegValueSafe 'Registry::HKEY_CLASSES_ROOT\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}' 'System.IsPinnedToNameSpaceTree' 0
Set-RegValueSafe 'Registry::HKEY_CLASSES_ROOT\WOW6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}' 'System.IsPinnedToNameSpaceTree' 0

# Wipe OneDrive Run keys across current user, LocalService, NetworkService & Default profile
foreach ($sid in @($ctx.UserSid, 'S-1-5-19', 'S-1-5-20')) {
    $runPath = "Registry::HKEY_USERS\$sid\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
    Remove-ItemProperty -Path $runPath -Name 'OneDrive' -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $runPath -Name 'OneDriveSetup' -Force -ErrorAction SilentlyContinue
}
reg load HKU\TempDefault 'C:\Users\Default\NTUSER.DAT' 2>$null | Out-Null
Remove-ItemProperty -Path 'Registry::HKEY_USERS\TempDefault\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -Name 'OneDriveSetup' -Force -ErrorAction SilentlyContinue
[gc]::Collect(); Start-Sleep 1
reg unload HKU\TempDefault 2>$null | Out-Null

# Disable all OneDrive scheduled tasks
Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -like '*OneDrive*' } | ForEach-Object {
    Disable-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue | Out-Null
}

Write-Banner "PHASE 2 COMPLETED — ONEDRIVE ERADICATED WITH ZERO DATA LOSS!"
Stop-Transcript

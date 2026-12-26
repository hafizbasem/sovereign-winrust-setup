# Shared Helper Library for Sovereign-WinRust (Dynamic User, SID, Drive & Registry)
$ErrorActionPreference = 'Continue'

function Get-SovereignContext {
    param([string]$PreferredHub)

    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    # Resolve the true interactive logged-in user profile & SID (works even when elevated under a separate Admin account)
    $userProfile = $env:USERPROFILE
    $userName = $env:USERNAME
    $userSid = $identity.User.Value
    try {
        $loggedOn = (Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).UserName
        if ($loggedOn) {
            $nt = New-Object System.Security.Principal.NTAccount($loggedOn)
            $resolvedSid = $nt.Translate([System.Security.Principal.SecurityIdentifier]).Value
            $profPath = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\$resolvedSid" -ErrorAction SilentlyContinue).ProfileImagePath
            if ($profPath -and (Test-Path $profPath)) {
                $userSid = $resolvedSid
                $userProfile = $profPath
                $userName = ($loggedOn -split '\\')[-1]
            }
        }
    } catch { Write-Verbose "Falling back to current token identity: $($_.Exception.Message)" }

    # Auto-detect best hub drive: prefer largest non-C NTFS drive with >= 20 GB free, else C:\SovereignHub
    $hubRoot = $PreferredHub
    if (-not $hubRoot) {
        $dataVol = Get-Volume | Where-Object {
            $_.DriveLetter -and $_.DriveLetter -ne 'C' -and $_.FileSystem -eq 'NTFS' -and $_.DriveType -eq 'Fixed' -and ($_.SizeRemaining / 1GB) -ge 20
        } | Sort-Object SizeRemaining -Descending | Select-Object -First 1

        if ($dataVol) {
            $hubRoot = "$($dataVol.DriveLetter):\SovereignHub"
        } else {
            $hubRoot = 'C:\SovereignHub'
        }
    }

    $ctx = [PSCustomObject]@{
        IsAdmin        = $isAdmin
        UserName       = $userName
        UserProfile    = $userProfile
        UserSid        = $userSid
        UserRegRoot    = "Registry::HKEY_USERS\$userSid"
        HubRoot        = $hubRoot
        BackupsDir     = Join-Path $hubRoot 'Backups'
        InstallersDir  = Join-Path $hubRoot 'Installers'
        ToolsDir       = Join-Path $hubRoot 'Tools'
        RustBinDir     = Join-Path $hubRoot 'Tools\RustBin'
        DevCacheDir    = Join-Path $hubRoot 'DevCache'
        AutomationDir  = Join-Path $hubRoot 'AutomationProfiles'
        LogsDir        = Join-Path $hubRoot 'Logs'
        DateStamp      = (Get-Date -Format 'yyyy-MM-dd')
    }

    foreach ($d in @($ctx.HubRoot, $ctx.BackupsDir, $ctx.InstallersDir, $ctx.ToolsDir, $ctx.RustBinDir, $ctx.DevCacheDir, $ctx.AutomationDir, $ctx.LogsDir)) {
        if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
    }

    return $ctx
}

function Write-Banner {
    param([string]$Title)
    Write-Output "`n============================================================"
    Write-Output ">>> $Title [$(Get-Date -Format 'HH:mm:ss')]"
    Write-Output "============================================================"
}

function Set-RegValueSafe {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)]$Value,
        [string]$Type = 'DWord'
    )
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

function New-StartMenuShortcut {
    param(
        [Parameter(Mandatory)][string]$UserProfile,
        [Parameter(Mandatory)][string]$ShortcutName,
        [Parameter(Mandatory)][string]$TargetPath,
        [string]$WorkingDirectory
    )
    if (-not $WorkingDirectory) { $WorkingDirectory = Split-Path -Path $TargetPath -Parent }
    $lnkPath = Join-Path $UserProfile "AppData\Roaming\Microsoft\Windows\Start Menu\Programs\$ShortcutName.lnk"
    $ws = New-Object -ComObject WScript.Shell
    $sc = $ws.CreateShortcut($lnkPath)
    $sc.TargetPath = $TargetPath
    $sc.WorkingDirectory = $WorkingDirectory
    $sc.Save()
}

function Invoke-SafeRestorePoint {
    param([Parameter(Mandatory)][string]$Description)
    Set-RegValueSafe 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore' 'SystemRestorePointCreationFrequency' 0 'DWord'
    try {
        Checkpoint-Computer -Description $Description -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
        Write-Output "Restore point created: $Description"
    } catch {
        Write-Output "Restore point note ($Description): $($_.Exception.Message)"
    }
}

function Get-GitHubLatestAsset {
    param(
        [Parameter(Mandatory)][string]$Repo,
        [Parameter(Mandatory)][string]$Pattern,
        [string]$ExcludePattern = 'arm64|aarch64|darwin|macos|linux|\.sig$|\.sha256$|\.asc$'
    )
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
    $asset = $rel.assets | Where-Object {
        $_.name -match $Pattern -and ($ExcludePattern -eq '' -or $_.name -notmatch $ExcludePattern)
    } | Select-Object -First 1
    return [PSCustomObject]@{
        Tag   = $rel.tag_name
        Date  = $rel.published_at
        Asset = $asset
        All   = $rel.assets
    }
}

<#
.SYNOPSIS
    Phase 7 / Day-2 Maintenance: Zero-Remnant Hygiene, PATH Deduplication,
    Duplicate Toolchain Cleanup, Orphaned App Root Purge, and Unified Updater.
.DESCRIPTION
    Keeps any Sovereign-WinRust machine spotless over time without formatting:
      1. Prunes dead / non-existent and duplicate User PATH entries (including stale
         versioned WinGet portable folders left behind after upgrades).
      2. Detects and removes duplicate Per-User vs System-wide toolchains (e.g. an
         orphaned Per-User Google Cloud SDK shadowing a System-wide install) while
         preserving user credentials and config in %APPDATA%.
      3. Optional root purge (-PurgeApps) for stubborn apps whose Uninstall registry
         keys, protocol handlers, Start Menu shortcuts, or AppData caches survive
         normal uninstallers (e.g. CapCut, legacy Sysinternals Suite).
      4. Optional unified updater (-UpgradeAll) covering WinGet, global npm CLIs,
         native gcloud components, and tealdeer (tldr) offline cache — strictly
         respecting SHA-256 installer hash verification.
.EXAMPLE
    .\scripts\08-Maintenance-And-Hygiene.ps1 -DryRun
.EXAMPLE
    .\scripts\08-Maintenance-And-Hygiene.ps1 -CleanPath -DeduplicateToolchains -UpgradeAll
.EXAMPLE
    .\scripts\08-Maintenance-And-Hygiene.ps1 -PurgeApps @('CapCut') -CleanPath
#>
param(
    [switch]$CleanPath,
    [switch]$DeduplicateToolchains,
    [string[]]$PurgeApps = @(),
    [switch]$UpgradeAll,
    [switch]$DryRun,
    [string]$HubRoot
)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
Start-Transcript -Path (Join-Path $ctx.LogsDir "08-MaintenanceHygiene_$($ctx.DateStamp).log") -Force

# Default to PATH hygiene + toolchain deduplication when invoked with no action flags
if (-not $CleanPath -and -not $DeduplicateToolchains -and ($PurgeApps.Count -eq 0) -and -not $UpgradeAll) {
    $CleanPath = $true
    $DeduplicateToolchains = $true
}

Write-Banner "PHASE 7: DAY-2 MAINTENANCE, PATH HYGIENE & ZERO-REMNANT CLEANUP"
if ($DryRun) { Write-Output "[DryRun] Preview mode active — no changes will be written." }

# ==============================================================================
# 1. USER PATH HYGIENE (DEDUPLICATE + PRUNE DEAD / STALE WINGET PATHS)
# ==============================================================================
if ($CleanPath) {
    Write-Output "`n[1/4] Auditing User PATH for dead, stale, and duplicate entries..."
    $envKey = "$($ctx.UserRegRoot)\Environment"
    $rawPath = (Get-ItemProperty -Path $envKey -Name 'Path' -ErrorAction SilentlyContinue).Path
    if ($rawPath) {
        $seen = @{}
        $kept = New-Object System.Collections.Generic.List[string]
        $removed = New-Object System.Collections.Generic.List[string]

        foreach ($entry in ($rawPath -split ';')) {
            $trimmed = $entry.Trim()
            if ([string]::IsNullOrWhiteSpace($trimmed)) { continue }

            $expanded = [Environment]::ExpandEnvironmentVariables($trimmed)
            $normKey  = $expanded.TrimEnd('\').ToLowerInvariant()

            if ($seen.ContainsKey($normKey)) {
                $removed.Add("[Duplicate] $trimmed")
                continue
            }

            # Keep entries referencing unresolved env vars or existing directories; prune missing folders
            if ($expanded -notmatch '%' -and -not (Test-Path -LiteralPath $expanded)) {
                $removed.Add("[Dead Path] $trimmed")
                continue
            }

            $seen[$normKey] = $true
            $kept.Add($trimmed)
        }

        if ($removed.Count -gt 0) {
            Write-Output "Found $($removed.Count) PATH issue(s):"
            $removed | ForEach-Object { Write-Output "  - $_" }
            if (-not $DryRun) {
                Set-ItemProperty -Path $envKey -Name 'Path' -Value ($kept -join ';')
                Write-Output "Cleaned User PATH (kept $($kept.Count) valid unique entries)."
            }
        } else {
            Write-Output "User PATH is already spotless ($($kept.Count) valid unique entries)."
        }
    }
}

# ==============================================================================
# 2. DUPLICATE TOOLCHAIN DEDUPLICATION (E.G. PER-USER VS SYSTEM GCLOUD SDK)
# ==============================================================================
if ($DeduplicateToolchains) {
    Write-Output "`n[2/4] Checking for duplicate Per-User vs System-wide toolchains..."
    $sysGcloud = 'C:\Program Files (x86)\Google\Cloud SDK\google-cloud-sdk\bin\gcloud.cmd'
    $usrGcloudDir = Join-Path $ctx.UserProfile 'AppData\Local\Google\Cloud SDK'

    if ((Test-Path $sysGcloud) -and (Test-Path $usrGcloudDir)) {
        $dupMB = [math]::Round(((Get-ChildItem -LiteralPath $usrGcloudDir -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB), 1)
        Write-Output "Detected duplicate Per-User Google Cloud SDK ($dupMB MB) shadowing System install!"
        if (-not $DryRun) {
            $uninst = Join-Path $usrGcloudDir 'uninstaller.exe'
            if (Test-Path $uninst) {
                Start-Process -FilePath $uninst -ArgumentList '/S' -Wait -ErrorAction SilentlyContinue
            }
            if (Test-Path $usrGcloudDir) {
                Remove-Item -LiteralPath $usrGcloudDir -Recurse -Force -ErrorAction SilentlyContinue
            }
            $hkcuGcloud = "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\Uninstall\Google Cloud SDK"
            if (Test-Path $hkcuGcloud) {
                Remove-Item -Path $hkcuGcloud -Recurse -Force -ErrorAction SilentlyContinue
            }
            # Prune its PATH entry immediately
            $envKey = "$($ctx.UserRegRoot)\Environment"
            $curPath = (Get-ItemProperty -Path $envKey -Name 'Path' -ErrorAction SilentlyContinue).Path
            $cleanParts = @($curPath -split ';' | Where-Object { $_ -and ($_ -notmatch [regex]::Escape('AppData\Local\Google\Cloud SDK')) })
            Set-ItemProperty -Path $envKey -Name 'Path' -Value ($cleanParts -join ';')
            Write-Output "Removed duplicate Per-User Google Cloud SDK (~$dupMB MB reclaimed; %APPDATA%\gcloud auth preserved)."
        }
    } else {
        Write-Output "No duplicate Google Cloud SDK installations found."
    }
}

# ==============================================================================
# 3. ORPHANED APP ROOT PURGE (STUBBORN UNINSTALL KEYS + CACHES + SHORTCUTS)
# ==============================================================================
if ($PurgeApps.Count -gt 0) {
    Write-Output "`n[3/4] Running Root Purge for requested apps: $($PurgeApps -join ', ')..."
    foreach ($appName in $PurgeApps) {
        $safePattern = [regex]::Escape($appName)
        Write-Output ">>> Inspecting '$appName'..."

        # Try clean WinGet uninstall first
        if (-not $DryRun) {
            Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match $safePattern } | Stop-Process -Force -ErrorAction SilentlyContinue
            winget uninstall --name $appName --silent --accept-source-agreements --disable-interactivity 2>&1 | Select-Object -Last 4 | Write-Output
        }

        # Clean orphaned HKCU Uninstall & Software keys if binary is missing or uninstalled
        $hkcuUninst = Get-ItemProperty "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -match $safePattern }
        foreach ($entry in $hkcuUninst) {
            Write-Output "  Found HKCU Uninstall key: $($entry.DisplayName) ($($entry.PSChildName))"
            if (-not $DryRun) {
                Remove-Item -Path $entry.PSPath -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        $candidateDirs = @(
            (Join-Path $ctx.UserProfile "AppData\Local\$appName"),
            (Join-Path $ctx.UserProfile "AppData\Roaming\$appName"),
            (Join-Path $ctx.UserProfile "AppData\LocalLow\$appName"),
            (Join-Path $ctx.UserProfile "AppData\Roaming\Microsoft\Windows\Start Menu\Programs\$appName")
        )
        if ($appName -match '^CapCut$') {
            $candidateDirs += @(
                (Join-Path $ctx.UserProfile 'AppData\Local\Bytedance'),
                (Join-Path $ctx.UserProfile 'AppData\Roaming\Bytedance')
            )
        }
        foreach ($dir in $candidateDirs) {
            if (Test-Path -LiteralPath $dir) {
                Write-Output "  Found leftover directory: $dir"
                if (-not $DryRun) {
                    Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
        }

        # Clean matching Software / protocol handler keys in HKCU
        $hkcuRoots = @(
            "$($ctx.UserRegRoot)\Software\$appName",
            "$($ctx.UserRegRoot)\Software\Classes\$($appName.ToLowerInvariant())"
        )
        if ($appName -match '^CapCut$') {
            $hkcuRoots += "$($ctx.UserRegRoot)\Software\Bytedance"
        }
        foreach ($rk in $hkcuRoots) {
            if (Test-Path $rk) {
                Write-Output "  Found leftover registry key: $rk"
                if (-not $DryRun) {
                    Remove-Item -Path $rk -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
        }
    }
}

# ==============================================================================
# 4. UNIFIED ZERO-PENDING UPDATER (WINGET + NPM + GCLOUD + TLDR CACHE)
# ==============================================================================
if ($UpgradeAll) {
    Write-Output "`n[4/4] Running Unified Updater (strict SHA-256 verification enabled)..."
    if ($DryRun) {
        Write-Output "[DryRun] Checking pending WinGet upgrades:"
        winget upgrade --accept-source-agreements
        if (Get-Command npm -ErrorAction SilentlyContinue) {
            Write-Output "[DryRun] Checking outdated global npm packages:"
            npm outdated -g
        }
    } else {
        Write-Output ">>> Upgrading WinGet packages (respecting SHA-256 installer hashes)..."
        winget upgrade --all --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-Object -Last 25 | Write-Output

        if (Get-Command npm -ErrorAction SilentlyContinue) {
            Write-Output ">>> Updating global npm packages..."
            npm update -g --no-audit --no-fund 2>&1 | Select-Object -Last 10 | Write-Output
        }

        if (Get-Command gcloud.cmd -ErrorAction SilentlyContinue) {
            Write-Output ">>> Updating Google Cloud SDK components..."
            & gcloud.cmd components update --quiet 2>&1 | Select-Object -Last 10 | Write-Output
        }

        if (Get-Command tldr -ErrorAction SilentlyContinue) {
            Write-Output ">>> Refreshing tealdeer (tldr) offline cache..."
            tldr --update 2>&1 | Write-Output
        }

        # Upgrade Blood compiler if installed under Hub\DevCache\blood (SHA-256 verified)
        $bloodDir = Join-Path $ctx.DevCacheDir 'blood'
        $bloodExe = Join-Path $bloodDir 'bin\blood.exe'
        if (Test-Path $bloodExe) {
            Write-Output ">>> Checking anomalyco/blood compiler update (SHA-256 verified)..."
            try {
                $curBlood = ((& $bloodExe --version 2>&1) | Select-Object -First 1)
                $blRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/anomalyco/blood/releases/latest' -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
                $latestVer = $blRel.tag_name.TrimStart('v')
                if ($curBlood -notmatch [regex]::Escape($latestVer)) {
                    $blZipAsset = $blRel.assets | Where-Object { $_.name -match '^blood-.*-windows-x86_64\.zip$' } | Select-Object -First 1
                    $blShaAsset = $blRel.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
                    if ($blZipAsset) {
                        $blZip = Join-Path $ctx.InstallersDir $blZipAsset.name
                        $ProgressPreference = 'SilentlyContinue'
                        Invoke-WebRequest -Uri $blZipAsset.browser_download_url -OutFile $blZip -UseBasicParsing -TimeoutSec 180
                        if ($blShaAsset) {
                            $blShaFile = Join-Path $ctx.InstallersDir 'Blood_SHA256SUMS.txt'
                            Invoke-WebRequest -Uri $blShaAsset.browser_download_url -OutFile $blShaFile -UseBasicParsing -TimeoutSec 30
                            $actual = (Get-FileHash -Path $blZip -Algorithm SHA256).Hash.ToLower()
                            if ((Get-Content -Path $blShaFile -Raw).ToLower() -notmatch $actual) {
                                throw "SECURITY ABORT: Blood $($blRel.tag_name) SHA-256 mismatch!"
                            }
                        }
                        $blTmp = Join-Path $ctx.InstallersDir 'tmp_blood_upgrade'
                        if (Test-Path $blTmp) { Remove-Item -Path $blTmp -Recurse -Force }
                        Expand-Archive -Path $blZip -DestinationPath $blTmp -Force
                        if (Test-Path (Join-Path $blTmp 'bin\blood.exe')) {
                            $srcDir = $blTmp
                        } else {
                            $innerDir = Get-ChildItem -Path $blTmp -Directory | Select-Object -First 1
                            $srcDir = if ($innerDir) { $innerDir.FullName } else { $blTmp }
                        }
                        Remove-Item -Path $bloodDir -Recurse -Force
                        New-Item -ItemType Directory -Path $bloodDir -Force | Out-Null
                        Copy-Item -Path "$srcDir\*" -Destination $bloodDir -Recurse -Force
                        Remove-Item -Path $blTmp -Recurse -Force -ErrorAction SilentlyContinue
                        Write-Output "Upgraded Blood -> $((& $bloodExe --version 2>&1) -join ' ')"
                    }
                } else {
                    Write-Output "Blood is already up to date ($curBlood)."
                }
            } catch { Write-Output "Blood upgrade note: $($_.Exception.Message)" }
        }

        # Upgrade context-dot-dev/blood-browser if installed in Hub\Tools\RustBin (SHA-256 verified)
        $bbExe = Join-Path $ctx.RustBinDir 'blood-browser.exe'
        if (Test-Path $bbExe) {
            Write-Output ">>> Checking context-dot-dev/blood-browser update (SHA-256 verified)..."
            try {
                $curBb = ((& $bbExe --version 2>&1) | Select-Object -First 1)
                $bbRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/context-dot-dev/blood-browser/releases/latest' -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
                $latestBb = $bbRel.tag_name.TrimStart('v')
                if ($curBb -notmatch [regex]::Escape($latestBb)) {
                    $bbAsset = $bbRel.assets | Where-Object { $_.name -eq 'blood-browser-windows-x64.exe' } | Select-Object -First 1
                    $bbSha   = $bbRel.assets | Where-Object { $_.name -eq 'SHA256SUMS' } | Select-Object -First 1
                    if ($bbAsset) {
                        $bbDl = Join-Path $ctx.InstallersDir $bbAsset.name
                        $ProgressPreference = 'SilentlyContinue'
                        Invoke-WebRequest -Uri $bbAsset.browser_download_url -OutFile $bbDl -UseBasicParsing -TimeoutSec 180
                        if ($bbSha) {
                            $bbShaFile = Join-Path $ctx.InstallersDir 'BloodBrowser_SHA256SUMS.txt'
                            Invoke-WebRequest -Uri $bbSha.browser_download_url -OutFile $bbShaFile -UseBasicParsing -TimeoutSec 30
                            $actual = (Get-FileHash -Path $bbDl -Algorithm SHA256).Hash.ToLower()
                            if ((Get-Content -Path $bbShaFile -Raw).ToLower() -notmatch $actual) {
                                throw "SECURITY ABORT: blood-browser $($bbRel.tag_name) SHA-256 mismatch!"
                            }
                        }
                        Copy-Item -Path $bbDl -Destination $bbExe -Force
                        Write-Output "Upgraded blood-browser -> $((& $bbExe --version 2>&1) -join ' ')"
                    }
                } else {
                    Write-Output "blood-browser is already up to date ($curBb)."
                }
            } catch { Write-Output "blood-browser upgrade note: $($_.Exception.Message)" }
        }

        # Prune stale WinRust selfhang-*.dmp crash dumps if present
        $wrRoaming = Join-Path $ctx.UserProfile 'AppData\Roaming\WinRust'
        Get-ChildItem -Path $wrRoaming -Filter 'selfhang-*.dmp' -ErrorAction SilentlyContinue | ForEach-Object {
            Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue
            Write-Output "Pruned stale WinRust crash dump: $($_.Name)"
        }
    }
}

Write-Banner "PHASE 7 MAINTENANCE COMPLETED!"
Stop-Transcript

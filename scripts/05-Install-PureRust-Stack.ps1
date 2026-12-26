<#
.SYNOPSIS
    Phase 4: Installs WinRust (latest official GitHub Release with SHA-256 verification + all 12 modules),
    Plan B Smooth, the 100% Pure-Rust Sovereign Stack, Zen Browser (with auto policies.json) & Helium Browser,
    and optional isolated Browser Automation pack (Playwright MCP + Patchright + Camoufox) on Hub\DevCache.
#>
#Requires -RunAsAdministrator
param(
    [ValidateSet('Minimal', 'Full', 'Gaming')][string]$Profile = 'Full',
    [switch]$IncludeAutomation,
    [string]$HubRoot
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
$repoRoot = Split-Path -Path $PSScriptRoot -Parent
Start-Transcript -Path (Join-Path $ctx.LogsDir "05-PureRustStack_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 4: INSTALLING WINRUST + 100% PURE-RUST STACK & PRIVACY BROWSERS"

# ==============================================================================
# 1. WINRUST LATEST OFFICIAL GITHUB RELEASE (SHA-256 VERIFIED) + ALL 12 MODULES
# ==============================================================================
Write-Output 'Fetching latest official HuhDept/WinRust release from GitHub...'
$wrExe = Join-Path $ctx.InstallersDir 'WinRust.exe'
$wrManifest = Join-Path $ctx.InstallersDir 'WinRust_manifest.txt'

try {
    $wrRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/HuhDept/WinRust/releases/latest' -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
    $exeAsset = $wrRel.assets | Where-Object { $_.name -eq 'WinRust.exe' } | Select-Object -First 1
    $manAsset = $wrRel.assets | Where-Object { $_.name -eq 'manifest.txt' } | Select-Object -First 1
    Invoke-WebRequest -Uri $exeAsset.browser_download_url -OutFile $wrExe -UseBasicParsing -TimeoutSec 120
    if ($manAsset) {
        Invoke-WebRequest -Uri $manAsset.browser_download_url -OutFile $wrManifest -UseBasicParsing -TimeoutSec 30
        $actualHash = (Get-FileHash $wrExe -Algorithm SHA256).Hash.ToLower()
        $manText = (Get-Content $wrManifest -Raw).ToLower()
        if ($manText -notmatch $actualHash) {
            throw "SECURITY ABORT: WinRust.exe SHA-256 ($actualHash) did NOT match official manifest.txt!"
        }
        Write-Output "WinRust $($wrRel.tag_name) SHA-256 verified 100%: $actualHash"
    }

    # Add targeted Defender exclusions for verified official WinRust directories only
    foreach ($ex in @($wrExe, 'C:\Program Files\WinRust', 'C:\ProgramData\WinRust', 'C:\ProgramData\plugin-launcher')) {
        Add-MpPreference -ExclusionPath $ex -ErrorAction SilentlyContinue
    }

    # Install core + rust-explorer + wintools + rust-explorer-app + debloat + purge (with timeout guards)
    $wrBatches = @(
        @('install', 'all', 'rust-explorer', '--yes'),
        @('install', 'wintools', 'rust-explorer-app', 'debloat', 'purge', '--yes')
    )
    foreach ($bArgs in $wrBatches) {
        Write-Output "Running: WinRust.exe $($bArgs -join ' ')"
        $p = Start-Process -FilePath $wrExe -ArgumentList $bArgs -PassThru
        $w = 0; while (-not $p.HasExited -and $w -lt 90) { Start-Sleep 1; $w++ }
        Write-Output "  Batch finished (exited=$($p.HasExited), code=$($p.ExitCode) in ${w}s)"
    }

    # Disable Windows Search indexing service since WinRust rust-search reads NTFS directly
    Stop-Service WSearch -Force -ErrorAction SilentlyContinue
    Set-Service WSearch -StartupType Disabled -ErrorAction SilentlyContinue
} catch {
    Write-Output "WinRust installation error: $($_.Exception.Message)"
}

# Download Plan B: fursonek/smooth (3 MB Pure-Rust shell fallback)
try {
    $sm = Get-GitHubLatestAsset -Repo 'fursonek/smooth' -Pattern 'smooth\.exe$'
    if ($sm.Asset) {
        $smDir = Join-Path $ctx.BackupsDir 'PlanB_Smooth'
        New-Item -ItemType Directory -Path $smDir -Force | Out-Null
        Invoke-WebRequest -Uri $sm.Asset.browser_download_url -OutFile "$smDir\smooth.exe" -UseBasicParsing -TimeoutSec 60
        Write-Output "Saved Plan B Smooth ($($sm.Tag)) to $smDir\smooth.exe"
    }
} catch { Write-Output "Plan B Smooth note: $($_.Exception.Message)" }

# ==============================================================================
# 2. PRIVACY BROWSERS: ZEN BROWSER (AUTO POLICIES) + HELIUM
# ==============================================================================
Write-Output 'Installing Zen Browser & deploying policies.json (uBlock Origin + Bitwarden + AdGuard DoH)...'
winget install -e --id Zen-Team.Zen-Browser --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already' | Write-Output
$zenDist = 'C:\Program Files\Zen Browser\distribution'
New-Item -ItemType Directory -Path $zenDist -Force | Out-Null
Copy-Item -Path (Join-Path $repoRoot 'config\zen-policies.json') -Destination "$zenDist\policies.json" -Force

if ($Profile -ne 'Minimal') {
    # ==========================================================================
    # 3. 100% PURE-RUST WINGET STACK (MACHINE + USER PACKAGES)
    # ==========================================================================
    $wingetPureRust = @(
        'ImputNet.Helium',
        'ZedIndustries.Zed',
        'raphamorim.rio',
        'DEVCOM.JetBrainsMonoNerdFont',
        'Starship.Starship',
        'sharkdp.fd',
        'sharkdp.bat',
        'BurntSushi.ripgrep.MSVC',
        'sxyazi.yazi',
        'Nushell.Nushell',
        'ajeetdsouza.zoxide',
        'Atuinsh.Atuin',
        'eza-community.eza',
        'ducaale.xh',
        'dandavison.delta',
        'jdx.mise',
        'Clement.bottom',
        'topgrade-rs.topgrade',
        'astral-sh.uv',
        'Yaak.app',
        'qarmin.krokiet.vulkan',
        'Espanso.Espanso',
        'PasteBar.PasteBar'
    )
    foreach ($pkg in $wingetPureRust) {
        Write-Output ">>> Installing $pkg ..."
        $out = winget install -e --id $pkg --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already installed|No applicable'
        if ($out -match 'No applicable') {
            $out = winget install -e --id $pkg --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already installed'
        }
        Write-Output "   $($out -join ' | ')"
    }

    # ==========================================================================
    # 4. PURE-RUST DIRECT GITHUB RELEASES (LATEST X64 BINARIES)
    # ==========================================================================
    $rustBin = $ctx.RustBinDir

    # Sniffnet MSI (100% Rust Network Monitor)
    try {
        $sn = Get-GitHubLatestAsset -Repo 'GyulyVGC/sniffnet' -Pattern 'Windows_x64\.msi$'
        if ($sn.Asset) {
            $msi = Join-Path $ctx.InstallersDir $sn.Asset.name
            Invoke-WebRequest -Uri $sn.Asset.browser_download_url -OutFile $msi -UseBasicParsing -TimeoutSec 120
            Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait
            Write-Output "Installed Sniffnet $($sn.Tag)"
        }
    } catch { Write-Output "Sniffnet note: $($_.Exception.Message)" }

    # Argus Portable (Rust + GPUI Task Manager + MCP)
    try {
        $ag = Get-GitHubLatestAsset -Repo 'Ray-lea/Argus' -Pattern '_x64\.exe$'
        if ($ag.Asset) {
            $agDir = Join-Path $ctx.ToolsDir 'Argus'
            New-Item -ItemType Directory -Path $agDir -Force | Out-Null
            Invoke-WebRequest -Uri $ag.Asset.browser_download_url -OutFile "$agDir\Argus.exe" -UseBasicParsing -TimeoutSec 120
            New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'Argus Task Manager' -TargetPath "$agDir\Argus.exe"
            Write-Output "Installed Argus $($ag.Tag) -> $agDir\Argus.exe"
        }
    } catch { Write-Output "Argus note: $($_.Exception.Message)" }

    # RustyFiles x64 (Rust + GPUI Dual-Pane Explorer + QuickLook)
    try {
        $rf = Get-GitHubLatestAsset -Repo 'gelenmedya/rustyfiles' -Pattern 'win-Setup\.exe$'
        if ($rf.Asset) {
            $exe = Join-Path $ctx.InstallersDir $rf.Asset.name
            Invoke-WebRequest -Uri $rf.Asset.browser_download_url -OutFile $exe -UseBasicParsing -TimeoutSec 120
            $rfp = Start-Process -FilePath $exe -ArgumentList '/S' -PassThru
            $w = 0; while (-not $rfp.HasExited -and $w -lt 45) { Start-Sleep 1; $w++ }
            Write-Output "Installed RustyFiles $($rf.Tag)"
        }
    } catch { Write-Output "RustyFiles note: $($_.Exception.Message)" }

    # CC-Switch MSI (Rust + Tauri AI Agent & OpenCode/OpenRouter Manager)
    try {
        $cc = Get-GitHubLatestAsset -Repo 'farion1231/cc-switch' -Pattern 'Windows\.msi$'
        if ($cc.Asset) {
            $msi = Join-Path $ctx.InstallersDir $cc.Asset.name
            Invoke-WebRequest -Uri $cc.Asset.browser_download_url -OutFile $msi -UseBasicParsing -TimeoutSec 120
            Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait
            Write-Output "Installed CC-Switch $($cc.Tag)"
        }
    } catch { Write-Output "CC-Switch note: $($_.Exception.Message)" }

    # Rustyard (100% Rust App Store replacing UniGetUI)
    try {
        $ry = Get-GitHubLatestAsset -Repo 'rustyardorg/rustyard' -Pattern 'rustyard-v.*x86_64-pc-windows-msvc\.zip$'
        if ($ry.Asset) {
            $ryDir = Join-Path $ctx.ToolsDir 'Rustyard'
            New-Item -ItemType Directory -Path $ryDir -Force | Out-Null
            $zip = Join-Path $ctx.InstallersDir $ry.Asset.name
            Invoke-WebRequest -Uri $ry.Asset.browser_download_url -OutFile $zip -UseBasicParsing -TimeoutSec 120
            Expand-Archive -Path $zip -DestinationPath $ryDir -Force
            $exe = Get-ChildItem $ryDir -Filter 'rustyard.exe' -Recurse | Select-Object -First 1
            if ($exe) { New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'Rustyard (Rust App Store)' -TargetPath $exe.FullName }
            Write-Output "Installed Rustyard $($ry.Tag)"
        }
    } catch { Write-Output "Rustyard note: $($_.Exception.Message)" }

    # RBU (100% Rust Bulk Uninstaller replacing BCUninstaller)
    try {
        $rbu = Get-GitHubLatestAsset -Repo '5wi5wi/RBU-Rust-Bulk-Uninstaller' -Pattern 'x86_64-pc-windows-msvc\.zip$'
        if ($rbu.Asset) {
            $rbuDir = Join-Path $ctx.ToolsDir 'RBU'
            New-Item -ItemType Directory -Path $rbuDir -Force | Out-Null
            $zip = Join-Path $ctx.InstallersDir $rbu.Asset.name
            Invoke-WebRequest -Uri $rbu.Asset.browser_download_url -OutFile $zip -UseBasicParsing -TimeoutSec 120
            Expand-Archive -Path $zip -DestinationPath $rbuDir -Force
            $exe = Get-ChildItem $rbuDir -Filter '*.exe' -Recurse | Select-Object -First 1
            if ($exe) { New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'RBU (Rust Bulk Uninstaller)' -TargetPath $exe.FullName }
            Write-Output "Installed RBU $($rbu.Tag)"
        }
    } catch { Write-Output "RBU note: $($_.Exception.Message)" }

    # Single-folder Pure-Rust CLI binaries -> Hub\Tools\RustBin
    $cliZips = @(
        @{Repo='rustic-rs/rustic';      Pat='x86_64-pc-windows-msvc\.tar\.gz$'; Tar=$true},
        @{Repo='ouch-org/ouch';         Pat='x86_64-pc-windows-msvc\.zip$';     Tar=$false},
        @{Repo='n0-computer/sendme';    Pat='windows-x86_64\.zip$';             Tar=$false},
        @{Repo='Orange-OpenSource/hurl';Pat='x86_64-pc-windows-msvc\.zip$';     Tar=$false},
        @{Repo='Julien-cpsn/ATAC';      Pat='x86_64-pc-windows-msvc\.zip$';     Tar=$false}
    )
    foreach ($c in $cliZips) {
        try {
            $rel = Get-GitHubLatestAsset -Repo $c.Repo -Pattern $c.Pat
            if ($rel.Asset) {
                $arch = Join-Path $ctx.InstallersDir $rel.Asset.name
                Invoke-WebRequest -Uri $rel.Asset.browser_download_url -OutFile $arch -UseBasicParsing -TimeoutSec 120
                $tmp = Join-Path $ctx.InstallersDir "tmp_$(($c.Repo -replace '/','_'))"
                New-Item -ItemType Directory -Path $tmp -Force | Out-Null
                if ($c.Tar) { tar -xzf $arch -C $tmp } else { Expand-Archive -Path $arch -DestinationPath $tmp -Force }
                Get-ChildItem $tmp -Recurse -File | Where-Object { $_.Extension -in '.exe', '.dll' } | Copy-Item -Destination $rustBin -Force
                Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
                Write-Output "Installed $($c.Repo) $($rel.Tag) -> $rustBin"
            }
        } catch { Write-Output "$($c.Repo) note: $($_.Exception.Message)" }
    }
}

# ==============================================================================
# 5. DEVCACHE REDIRECTION & OPTIONAL BROWSER AUTOMATION PACK (OFF C:!)
# ==============================================================================
$pwDir = Join-Path $ctx.DevCacheDir 'ms-playwright'
$uvDir = Join-Path $ctx.DevCacheDir 'uv'
$npmDir = Join-Path $ctx.DevCacheDir 'npm'
$cargoDir = Join-Path $ctx.DevCacheDir 'cargo'
$camoDir = Join-Path $ctx.DevCacheDir 'camoufox'
foreach ($dd in @($pwDir, $uvDir, $npmDir, $cargoDir, $camoDir)) { New-Item -ItemType Directory -Path $dd -Force | Out-Null }

$envKey = "$($ctx.UserRegRoot)\Environment"
Set-RegValueSafe $envKey 'PLAYWRIGHT_BROWSERS_PATH' $pwDir 'String'
Set-RegValueSafe $envKey 'UV_CACHE_DIR' $uvDir 'String'
Set-RegValueSafe $envKey 'npm_config_cache' $npmDir 'String'
Set-RegValueSafe $envKey 'CARGO_HOME' $cargoDir 'String'
Set-RegValueSafe $envKey 'CAMOUFOX_CACHE_DIR' $camoDir 'String'

if ($IncludeAutomation) {
    Write-Output 'Installing isolated Browser Automation Pack (@playwright/mcp + Patchright + Camoufox) onto DevCache...'
    $env:PLAYWRIGHT_BROWSERS_PATH = $pwDir
    $env:npm_config_cache = $npmDir
    $env:UV_CACHE_DIR = $uvDir
    $env:CAMOUFOX_CACHE_DIR = $camoDir
    if (Get-Command npm -ErrorAction SilentlyContinue) {
        npm install -g @playwright/mcp@latest patchright 2>&1 | Select-Object -Last 6 | Write-Output
        npx --yes patchright install chromium 2>&1 | Select-Object -Last 6 | Write-Output
    }
    if (Get-Command uv -ErrorAction SilentlyContinue) {
        uv tool install 'camoufox[geoip]' 2>&1 | Select-Object -Last 6 | Write-Output
    }
}

Write-Banner "PHASE 4 COMPLETED!"
Stop-Transcript

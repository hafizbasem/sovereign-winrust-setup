<#
.SYNOPSIS
    Phase 4: Installs WinRust (WinRust-First absolute priority — SHA-256 verified),
    Plan B Smooth standby file, the Zero-Overlap 100% Pure-Rust Sovereign Stack
    (Dual Pure-Rust Stores: Altair App Store + Rustyard; no duplicate File Explorer,
    Task Manager, Disk Analyzer, Photo Viewer, or Code Editor by default),
    Helium Browser (default zero-bloat Chromium w/ 100% Chrome Web Store Extensions & built-in uBlock Origin;
    optional Zen Browser via -IncludeZen, optional Zed via -IncludeZed),
    and optional isolated Browser Automation pack (Playwright MCP + Patchright + Camoufox) on Hub\DevCache.
#>
#Requires -RunAsAdministrator
param(
    [ValidateSet('Minimal', 'Full', 'Gaming')][string]$Profile = 'Full',
    [switch]$IncludeAutomation,
    [switch]$IncludeBlood,
    [switch]$IncludeBloodBrowser,
    [switch]$IncludeOffice,
    [switch]$IncludeZen,
    [switch]$IncludeZed,
    [switch]$UseSkim,
    [string]$HubRoot
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
$repoRoot = Split-Path -Path $PSScriptRoot -Parent
Start-Transcript -Path (Join-Path $ctx.LogsDir "05-PureRustStack_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 4: WINRUST-FIRST ZERO-OVERLAP 100% PURE-RUST STACK"

# ==============================================================================
# 1. WINRUST LATEST OFFICIAL GITHUB RELEASE (SHA-256 VERIFIED) — ABSOLUTE PRIORITY
#    WinRust natively owns: Taskbar (topbar), Shell & File Explorer (rust-explorer),
#    Instant NTFS Search (rust-search), Task Manager + rs-du (rtaskmgr-win32),
#    Disk Usage Map (wiztree/WinRust Disk), Photo Viewer (photoview), Settings
#    (rust-settings), Shortcuts (rust-shortcuts), Notepad/Calc/MediaPlayer/Regedit
#    (wintools), Debloat & Purge. ZERO duplicate external replacements installed!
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

    # Add targeted Defender exclusions for verified official WinRust & DevCache/Tools paths only (never whole drives)
    foreach ($ex in @($wrExe, 'C:\Program Files\WinRust', 'C:\ProgramData\WinRust', 'C:\ProgramData\plugin-launcher', $ctx.DevCacheDir, $ctx.ToolsDir)) {
        Add-MpPreference -ExclusionPath $ex -ErrorAction SilentlyContinue
    }

    # Install core + rust-explorer + wintools + debloat + purge (omitting redundant rust-explorer-app)
    $wrBatches = @(
        @('install', 'all', 'rust-explorer', '--yes'),
        @('install', 'wintools', 'debloat', 'purge', '--yes')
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

# Save Plan B: fursonek/smooth (3 MB standby executable in Backups — NOT installed as a running app)
try {
    $sm = Get-GitHubLatestAsset -Repo 'fursonek/smooth' -Pattern 'smooth\.exe$'
    if ($sm.Asset) {
        $smDir = Join-Path $ctx.BackupsDir 'PlanB_Smooth'
        New-Item -ItemType Directory -Path $smDir -Force | Out-Null
        Invoke-WebRequest -Uri $sm.Asset.browser_download_url -OutFile "$smDir\smooth.exe" -UseBasicParsing -TimeoutSec 60
        Write-Output "Saved emergency standby Plan B Smooth ($($sm.Tag)) to $smDir\smooth.exe"
    }
} catch { Write-Output "Plan B Smooth note: $($_.Exception.Message)" }

# ==============================================================================
# 2. PRIMARY PRIVACY CHROMIUM BROWSER: HELIUM (100% CHROME EXTENSIONS + UBLOCK)
#    Optional Gecko alternative: Zen Browser via -IncludeZen (with auto policies.json)
# ==============================================================================
Write-Output 'Installing Helium Browser (ImputNet.Helium — zero-bloat Chromium w/ 100% Chrome Web Store Extensions & built-in uBlock Origin)...'
$helOut = winget install -e --id ImputNet.Helium --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already|No applicable'
if ($helOut -match 'No applicable') {
    $helOut = winget install -e --id ImputNet.Helium --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already'
}
Write-Output "   $($helOut -join ' | ')"

if ($IncludeZen) {
    Write-Output 'Installing optional Zen Browser & deploying policies.json (uBlock Origin + Bitwarden + AdGuard DoH)...'
    winget install -e --id Zen-Team.Zen-Browser --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already' | Write-Output
    $zenDist = 'C:\Program Files\Zen Browser\distribution'
    New-Item -ItemType Directory -Path $zenDist -Force | Out-Null
    Copy-Item -Path (Join-Path $repoRoot 'config\zen-policies.json') -Destination "$zenDist\policies.json" -Force
}

if ($Profile -ne 'Minimal') {
    # ==========================================================================
    # 3. PREREQUISITES + ZERO-OVERLAP 100% PURE-RUST WINGET STACK
    #    Includes PowerShell 7 (required by Rio & profile) and Git (required by Delta).
    #    No RustyFiles/Yazi (WinRust rust-explorer), no Argus/bottom (WinRust
    #    rtaskmgr-win32), no WizTree/dua (WinRust Disk), no Oculante (WinRust
    #    photoview), no Nushell (PowerShell 7 + Rio), no Zed by default (opt-in via -IncludeZed).
    # ==========================================================================
    $wingetPureRust = @(
        'Microsoft.PowerShell',          # PowerShell 7 (pwsh.exe for Rio OLED terminal & profile)
        'Git.Git',                       # Git CLI (paired with Rust delta diff pager)
        'raphamorim.rio',                # GPU OLED Terminal (Pure Rust)
        'DEVCOM.JetBrainsMonoNerdFont',  # Terminal Font
        'Starship.Starship',             # Shell Prompt (Pure Rust)
        'eza-community.eza',             # Modern ls (Pure Rust)
        'sharkdp.fd',                    # Modern find (Pure Rust)
        'BurntSushi.ripgrep.MSVC',       # Modern grep (Pure Rust)
        'sharkdp.bat',                   # Modern cat (Pure Rust)
        'ajeetdsouza.zoxide',            # Smart cd (Pure Rust)
        'Atuinsh.Atuin',                 # Shell History DB (Pure Rust)
        'dandavison.delta',              # Git Diff Pager (Pure Rust)
        'StephanDilly.gitui',            # Fast Terminal Git TUI (Pure Rust, replaces Go lazygit)
        'dbrgn.tealdeer',                # Ultra-fast tldr command examples (Pure Rust)
        'Byron.dua-cli',                 # Interactive Terminal Disk Usage & Cleaner (Pure Rust)
        'FujiApple.Trippy',              # Live Network Diagnostic & Traceroute TUI (Pure Rust)
        'ducaale.xh',                    # Fast HTTP CLI (Pure Rust)
        'jdx.mise',                      # Runtime Version Manager (Pure Rust)
        'astral-sh.uv',                  # Ultra-fast Python/Tool Manager (Pure Rust)
        'topgrade-rs.topgrade',          # Unified One-Command Updater (Pure Rust)
        'Yaak.app',                      # GUI API Client (Rust + Tauri)
        'qarmin.krokiet.vulkan',         # Duplicate & Similar Media Cleaner (Pure Rust + Slint)
        'Espanso.Espanso',               # System-Wide Text Expander (Pure Rust)
        'PasteBar.PasteBar'              # Clipboard Manager (Rust + Tauri)
    )
    if ($IncludeZed) { $wingetPureRust += 'ZedIndustries.Zed' }
    if ($IncludeOffice) {
        # 100% Pure-Rust ArtCraft Office & PDF Suite (DOCX / PDF / XLSX / PPTX)
        $wingetPureRust += @(
            'ArtCraft.WordCraft',
            'ArtCraft.PdfCraft',
            'ArtCraft.GridCraft',
            'ArtCraft.DeckCraft'
        )
    }
    if ($IncludeAutomation -and -not (Get-Command npm -ErrorAction SilentlyContinue)) {
        $wingetPureRust += 'OpenJS.NodeJS.LTS'
    }

    foreach ($pkg in $wingetPureRust) {
        Write-Output ">>> Installing $pkg ..."
        $out = winget install -e --id $pkg --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already installed|No applicable'
        if ($out -match 'No applicable') {
            $out = winget install -e --id $pkg --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Select-String 'Successfully|already installed'
        }
        Write-Output "   $($out -join ' | ')"
    }

    # Prime tealdeer (tldr) offline cache immediately so tldr commands work on first run
    if (Get-Command tldr -ErrorAction SilentlyContinue) {
        tldr --update 2>&1 | Select-Object -Last 2 | Write-Output
    }

    # Optional 100% Pure-Rust Fuzzy Finder: skim-rs/skim (native Windows MSVC) instead of Go fzf
    if ($UseSkim) {
        try {
            $sk = Get-GitHubLatestAsset -Repo 'skim-rs/skim' -Pattern 'x86_64-pc-windows-msvc\.zip$'
            if ($sk.Asset) {
                $arch = Join-Path $ctx.InstallersDir $sk.Asset.name
                Invoke-WebRequest -Uri $sk.Asset.browser_download_url -OutFile $arch -UseBasicParsing -TimeoutSec 120
                $tmp = Join-Path $ctx.InstallersDir 'tmp_skim'
                New-Item -ItemType Directory -Path $tmp -Force | Out-Null
                Expand-Archive -Path $arch -DestinationPath $tmp -Force
                Get-ChildItem $tmp -Recurse -Filter 'sk.exe' | Copy-Item -Destination $ctx.RustBinDir -Force
                Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
                Write-Output "Installed Pure-Rust skim ($($sk.Tag)) -> $($ctx.RustBinDir)\sk.exe"
            }
        } catch { Write-Output "skim note: $($_.Exception.Message)" }
    }

    # ==========================================================================
    # 4. ZERO-OVERLAP PURE-RUST DIRECT GITHUB RELEASES (LATEST X64 BINARIES)
    #    Dual Complementary Pure-Rust Stores:
    #      - Altair App Store (Pure Rust + GPUI): All Windows apps (WinGet/Store/
    #        Scoop/GitHub) + Clean Uninstall Quarantine & Orphan Cleanup (replaces RBU)
    #      - Rustyard (Pure Rust + Iced): Rust-alternatives discovery (`oxidize`) + MCP Server
    # ==========================================================================
    $rustBin = $ctx.RustBinDir

    # Altair App Store (Pure Rust + GPUI — SHA-256 verified against SHA256SUMS.txt)
    try {
        $altRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/dcryptoniun/AltairAppStore/releases/latest' -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
        $altZip = $altRel.assets | Where-Object { $_.name -match 'windows-x64-portable\.zip$' } | Select-Object -First 1
        $altSha = $altRel.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
        if ($altZip) {
            $altDir = Join-Path $ctx.ToolsDir 'Altair'
            New-Item -ItemType Directory -Path $altDir -Force | Out-Null
            $zipFile = Join-Path $ctx.InstallersDir $altZip.name
            Invoke-WebRequest -Uri $altZip.browser_download_url -OutFile $zipFile -UseBasicParsing -TimeoutSec 120
            if ($altSha) {
                $shaFile = Join-Path $ctx.InstallersDir 'Altair_SHA256SUMS.txt'
                Invoke-WebRequest -Uri $altSha.browser_download_url -OutFile $shaFile -UseBasicParsing -TimeoutSec 30
                $actual = (Get-FileHash $zipFile -Algorithm SHA256).Hash.ToLower()
                if ((Get-Content $shaFile -Raw).ToLower() -notmatch $actual) {
                    throw "SECURITY ABORT: Altair App Store SHA-256 mismatch!"
                }
            }
            Expand-Archive -Path $zipFile -DestinationPath $altDir -Force
            $exe = Get-ChildItem $altDir -Filter '*altair*.exe' -Recurse | Where-Object { $_.Name -notmatch 'elevator' } | Select-Object -First 1
            if ($exe) { New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'Altair App Store (Rust+GPUI)' -TargetPath $exe.FullName }
            Write-Output "Installed Altair App Store $($altRel.tag_name) -> $altDir"
        }
    } catch { Write-Output "Altair App Store note: $($_.Exception.Message)" }

    # Rustyard (Pure Rust + Iced — Rust App Discovery, `oxidize` & MCP Server — SHA-256 verified)
    try {
        $ry = Get-GitHubLatestAsset -Repo 'rustyardorg/rustyard' -Pattern 'rustyard-v.*x86_64-pc-windows-msvc\.zip$'
        if ($ry.Asset) {
            $ryDir = Join-Path $ctx.ToolsDir 'Rustyard'
            New-Item -ItemType Directory -Path $ryDir -Force | Out-Null
            $zip = Join-Path $ctx.InstallersDir $ry.Asset.name
            Invoke-WebRequest -Uri $ry.Asset.browser_download_url -OutFile $zip -UseBasicParsing -TimeoutSec 120
            $rySha = $ry.All | Where-Object { $_.name -eq "$($ry.Asset.name).sha256" } | Select-Object -First 1
            if ($rySha) {
                $shaFile = Join-Path $ctx.InstallersDir $rySha.name
                Invoke-WebRequest -Uri $rySha.browser_download_url -OutFile $shaFile -UseBasicParsing -TimeoutSec 30
                $actual = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
                if ((Get-Content $shaFile -Raw).ToLower() -notmatch $actual) {
                    throw "SECURITY ABORT: Rustyard SHA-256 mismatch!"
                }
                Write-Output "Rustyard $($ry.Tag) SHA-256 verified 100%: $actual"
            }
            Expand-Archive -Path $zip -DestinationPath $ryDir -Force
            $exe = Get-ChildItem $ryDir -Filter 'rustyard.exe' -Recurse | Select-Object -First 1
            if ($exe) { New-StartMenuShortcut -UserProfile $ctx.UserProfile -ShortcutName 'Rustyard (Rust Discovery & MCP)' -TargetPath $exe.FullName }
            Write-Output "Installed Rustyard $($ry.Tag)"
        }
    } catch { Write-Output "Rustyard note: $($_.Exception.Message)" }

    # Sniffnet MSI (100% Pure Rust Network Monitor)
    try {
        $sn = Get-GitHubLatestAsset -Repo 'GyulyVGC/sniffnet' -Pattern 'Windows_x64\.msi$'
        if ($sn.Asset) {
            $msi = Join-Path $ctx.InstallersDir $sn.Asset.name
            Invoke-WebRequest -Uri $sn.Asset.browser_download_url -OutFile $msi -UseBasicParsing -TimeoutSec 120
            Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait
            Write-Output "Installed Sniffnet $($sn.Tag)"
        }
    } catch { Write-Output "Sniffnet note: $($_.Exception.Message)" }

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

    # Zero-Overlap Single-Folder Pure-Rust CLI Binaries -> Hub\Tools\RustBin
    # rustic (Encrypted Backup), ouch (Tar/Zst/Xz Archives), sendme (Iroh P2P Transfer)
    $cliZips = @(
        @{Repo='rustic-rs/rustic';   Pat='x86_64-pc-windows-msvc\.tar\.gz$'; Tar=$true},
        @{Repo='ouch-org/ouch';      Pat='x86_64-pc-windows-msvc\.zip$';     Tar=$false},
        @{Repo='n0-computer/sendme'; Pat='windows-x86_64\.zip$';             Tar=$false}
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
$bloodDir = Join-Path $ctx.DevCacheDir 'blood'
foreach ($dd in @($pwDir, $uvDir, $npmDir, $cargoDir, $camoDir)) { New-Item -ItemType Directory -Path $dd -Force | Out-Null }

$envKey = "$($ctx.UserRegRoot)\Environment"
Set-RegValueSafe $envKey 'PLAYWRIGHT_BROWSERS_PATH' $pwDir 'String'
Set-RegValueSafe $envKey 'UV_CACHE_DIR' $uvDir 'String'
Set-RegValueSafe $envKey 'npm_config_cache' $npmDir 'String'
Set-RegValueSafe $envKey 'CARGO_HOME' $cargoDir 'String'
Set-RegValueSafe $envKey 'CAMOUFOX_CACHE_DIR' $camoDir 'String'

if ($IncludeBlood) {
    Write-Output 'Installing latest official anomalyco/blood toolchain (SHA-256 verified) onto DevCache...'
    try {
        $blRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/anomalyco/blood/releases/latest' -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
        $blZipAsset = $blRel.assets | Where-Object { $_.name -match '^blood-.*-windows-x86_64\.zip$' } | Select-Object -First 1
        $blShaAsset = $blRel.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
        if ($blZipAsset) {
            $blZip = Join-Path $ctx.InstallersDir $blZipAsset.name
            Invoke-WebRequest -Uri $blZipAsset.browser_download_url -OutFile $blZip -UseBasicParsing -TimeoutSec 180
            if ($blShaAsset) {
                $blShaFile = Join-Path $ctx.InstallersDir 'Blood_SHA256SUMS.txt'
                Invoke-WebRequest -Uri $blShaAsset.browser_download_url -OutFile $blShaFile -UseBasicParsing -TimeoutSec 30
                $actual = (Get-FileHash -Path $blZip -Algorithm SHA256).Hash.ToLower()
                $shaText = (Get-Content -Path $blShaFile -Raw).ToLower()
                if ($shaText -notmatch $actual) {
                    throw "SECURITY ABORT: Blood $($blRel.tag_name) SHA-256 ($actual) did NOT match SHA256SUMS.txt!"
                }
                Write-Output "Blood $($blRel.tag_name) SHA-256 verified 100%: $actual"
            }
            $blTmp = Join-Path $ctx.InstallersDir 'tmp_blood'
            if (Test-Path $blTmp) { Remove-Item -Path $blTmp -Recurse -Force }
            Expand-Archive -Path $blZip -DestinationPath $blTmp -Force
            if (Test-Path (Join-Path $blTmp 'bin\blood.exe')) {
                $srcDir = $blTmp
            } else {
                $innerDir = Get-ChildItem -Path $blTmp -Directory | Select-Object -First 1
                $srcDir = if ($innerDir) { $innerDir.FullName } else { $blTmp }
            }
            if (Test-Path $bloodDir) { Remove-Item -Path $bloodDir -Recurse -Force }
            New-Item -ItemType Directory -Path $bloodDir -Force | Out-Null
            Copy-Item -Path "$srcDir\*" -Destination $bloodDir -Recurse -Force
            Remove-Item -Path $blTmp -Recurse -Force -ErrorAction SilentlyContinue
            Set-RegValueSafe $envKey 'BLOOD_HOME' $bloodDir 'String'
            $bloodExe = Join-Path $bloodDir 'bin\blood.exe'
            if (Test-Path $bloodExe) {
                Write-Output "Installed Blood -> $((& $bloodExe --version 2>&1) -join ' ')"
            }
            # Sync official Blood AI agent skill (SKILL.md + std.sig + pkg.sig) into user .agents/skills/blood
            $bloodSkillSrc = Join-Path $bloodDir 'share\blood\skill'
            if (Test-Path $bloodSkillSrc) {
                $bloodSkillDst = Join-Path $ctx.UserProfile '.agents\skills\blood'
                New-Item -ItemType Directory -Path $bloodSkillDst -Force | Out-Null
                Copy-Item -Path "$bloodSkillSrc\*" -Destination $bloodSkillDst -Recurse -Force
                Write-Output "Synced official Blood agent skill -> $bloodSkillDst"
            }
        }
    } catch { Write-Output "Blood toolchain note: $($_.Exception.Message)" }
}

if ($IncludeBloodBrowser) {
    Write-Output 'Installing context-dot-dev/blood-browser (single-binary Blood headless browser + MCP, SHA-256 verified)...'
    try {
        $bbRel = Invoke-RestMethod -Uri 'https://api.github.com/repos/context-dot-dev/blood-browser/releases/latest' -Headers @{'User-Agent' = 'Sovereign-WinRust'} -TimeoutSec 20
        $bbExeAsset = $bbRel.assets | Where-Object { $_.name -eq 'blood-browser-windows-x64.exe' } | Select-Object -First 1
        $bbShaAsset = $bbRel.assets | Where-Object { $_.name -eq 'SHA256SUMS' } | Select-Object -First 1
        if ($bbExeAsset) {
            $bbDl = Join-Path $ctx.InstallersDir $bbExeAsset.name
            Invoke-WebRequest -Uri $bbExeAsset.browser_download_url -OutFile $bbDl -UseBasicParsing -TimeoutSec 180
            if ($bbShaAsset) {
                $bbShaFile = Join-Path $ctx.InstallersDir 'BloodBrowser_SHA256SUMS.txt'
                Invoke-WebRequest -Uri $bbShaAsset.browser_download_url -OutFile $bbShaFile -UseBasicParsing -TimeoutSec 30
                $actual = (Get-FileHash -Path $bbDl -Algorithm SHA256).Hash.ToLower()
                if ((Get-Content -Path $bbShaFile -Raw).ToLower() -notmatch $actual) {
                    throw "SECURITY ABORT: blood-browser $($bbRel.tag_name) SHA-256 ($actual) did NOT match SHA256SUMS!"
                }
                Write-Output "blood-browser $($bbRel.tag_name) SHA-256 verified 100%: $actual"
            }
            $bbDest = Join-Path $ctx.RustBinDir 'blood-browser.exe'
            Copy-Item -Path $bbDl -Destination $bbDest -Force
            Write-Output "Installed blood-browser -> $((& $bbDest --version 2>&1) -join ' ')"
        }
    } catch { Write-Output "blood-browser note: $($_.Exception.Message)" }
}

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

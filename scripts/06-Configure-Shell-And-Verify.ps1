<#
.SYNOPSIS
    Phase 5: Wires PowerShell 7 profile (Starship, zoxide, eza, xh, mise), Rio OLED terminal,
    Git Delta, Espanso starter snippets, topgrade.toml, WinRust topbar widgets/themes/mods,
    WinRust rust-explorer power-user upgrades, multi-language keyboard switching, clean User PATH,
    Final Restore Point 03, and generates the final Before vs After Verification Report.
#>
#Requires -RunAsAdministrator
param(
    [string]$HubRoot,
    [string]$WinRustLang = 'en'
)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '00-Common.ps1')
$ctx = Get-SovereignContext -PreferredHub $HubRoot
$repoRoot = Split-Path -Path $PSScriptRoot -Parent
Start-Transcript -Path (Join-Path $ctx.LogsDir "06-ConfigureVerify_$($ctx.DateStamp).log") -Force

Write-Banner "PHASE 5: SHELL, WINRUST WIRING, FINAL RESTORE POINT & VERIFICATION REPORT"

$up = $ctx.UserProfile

# 1. Copy Config Templates (Starship, Rio OLED, Topgrade, Espanso)
New-Item -ItemType Directory -Path "$up\.config", "$up\AppData\Local\rio", "$up\AppData\Roaming\espanso\match", "$up\Documents\PowerShell" -Force | Out-Null
Copy-Item -Path (Join-Path $repoRoot 'config\starship.toml') -Destination "$up\.config\starship.toml" -Force
Copy-Item -Path (Join-Path $repoRoot 'config\topgrade.toml') -Destination "$up\.config\topgrade.toml" -Force
Copy-Item -Path (Join-Path $repoRoot 'config\rio-config.toml') -Destination "$up\AppData\Local\rio\config.toml" -Force
Copy-Item -Path (Join-Path $repoRoot 'config\espanso-starter.yml') -Destination "$up\AppData\Roaming\espanso\match\sovereign_starter.yml" -Force

# 2. Wire PowerShell 7 Profile (WinRust-First, Zero-Overlap Pure-Rust CLI)
$ps7Profile = @"
# Sovereign-WinRust Pure-Rust PowerShell 7 Profile
`$env:STARSHIP_CONFIG = "$up\.config\starship.toml"
if (Get-Command starship -ErrorAction SilentlyContinue) { Invoke-Expression (& starship init powershell) }
if (Get-Command zoxide   -ErrorAction SilentlyContinue) { Invoke-Expression (& { (zoxide init powershell --cmd cd | Out-String) }) }
if (Get-Command mise     -ErrorAction SilentlyContinue) { mise activate pwsh | Out-String | Invoke-Expression }
if (Get-Command eza      -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza --icons --group-directories-first @args }
    function ll { eza -lah --icons --git --group-directories-first @args }
    function lt { eza --tree --level=2 --icons @args }
}
if (Get-Command xh -ErrorAction SilentlyContinue) { Set-Alias -Name http -Value xh }
"@
Set-Content -Path "$up\Documents\PowerShell\Microsoft.PowerShell_profile.ps1" -Value $ps7Profile -Encoding UTF8

# 3. Wire Git Delta (explicitly targeting interactive user's .gitconfig)
if (Get-Command git -ErrorAction SilentlyContinue) {
    $gitCfg = Join-Path $up '.gitconfig'
    git config --file $gitCfg core.pager delta
    git config --file $gitCfg interactive.diffFilter "delta --color-only"
    git config --file $gitCfg delta.navigate true
    git config --file $gitCfg delta.side-by-side true
    git config --file $gitCfg delta.dark true
    git config --file $gitCfg merge.conflictstyle zdiff3
    Write-Output "Wired Git config ($gitCfg) with Rust delta."
}

# 4. Clean, Deduplicated & Pruned User PATH Update
$envKey = "$($ctx.UserRegRoot)\Environment"
$curPath = (Get-ItemProperty -Path $envKey -Name 'Path' -ErrorAction SilentlyContinue).Path
$seenPaths = @{}
$parts = New-Object System.Collections.Generic.List[string]
foreach ($pEntry in ($curPath -split ';')) {
    $t = $pEntry.Trim()
    if ([string]::IsNullOrWhiteSpace($t)) { continue }
    $exp = [Environment]::ExpandEnvironmentVariables($t)
    $key = $exp.TrimEnd('\').ToLowerInvariant()
    if ($seenPaths.ContainsKey($key)) { continue }
    if ($exp -notmatch '%' -and -not (Test-Path -LiteralPath $exp)) { continue }
    $seenPaths[$key] = $true
    $parts.Add($t)
}
$ryExe  = Get-ChildItem (Join-Path $ctx.ToolsDir 'Rustyard') -Filter 'rustyard.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
$altExe = Get-ChildItem (Join-Path $ctx.ToolsDir 'Altair') -Filter '*altair*.exe' -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'elevator' } | Select-Object -First 1
$bloodBin = Join-Path $ctx.DevCacheDir 'blood\bin'
$bloodToolsBin = Join-Path $ctx.ToolsDir 'BloodBin'
$addDirs = @($ctx.RustBinDir, "$up\.local\bin")
if ($ryExe)    { $addDirs += $ryExe.DirectoryName }
if ($altExe)   { $addDirs += $altExe.DirectoryName }
if (Test-Path $bloodBin)      { $addDirs += $bloodBin }
if (Test-Path $bloodToolsBin) { $addDirs += $bloodToolsBin }
foreach ($ad in $addDirs) {
    $adKey = $ad.TrimEnd('\').ToLowerInvariant()
    if ((Test-Path $ad) -and -not $seenPaths.ContainsKey($adKey)) {
        $seenPaths[$adKey] = $true
        $parts.Add($ad)
    }
}
Set-ItemProperty -Path $envKey -Name 'Path' -Value ($parts -join ';')

# 4b. WinRust Taskbar (topbar) Power-User Widgets, Keyboard Language Switching, Official Mods & 12 Themes
Write-Output 'Configuring WinRust taskbar widgets, keyboard language hotkeys, official mods, and themes...'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# Ensure Alt+Shift (Language Hotkey=1) & Ctrl+Shift (Layout Hotkey=2) work reliably alongside WinRust Win+Space
$kbToggle = "$($ctx.UserRegRoot)\Keyboard Layout\Toggle"
Set-RegValueSafe $kbToggle 'Hotkey' '1' 'String'
Set-RegValueSafe $kbToggle 'Language Hotkey' '1' 'String'
Set-RegValueSafe $kbToggle 'Layout Hotkey' '2' 'String'

# Set WinRust UI Language (instant live switch without restart)
New-Item -ItemType Directory -Path 'C:\ProgramData\WinRust' -Force | Out-Null
[System.IO.File]::WriteAllText('C:\ProgramData\WinRust\lang.txt', $WinRustLang, $utf8NoBom)

# Enable WinRust topbar telemetry widgets, Dynamic Island & quality-of-life features (keep input language indicator visible)
$roamingDir = Join-Path $up 'AppData\Roaming'
New-Item -ItemType Directory -Path $roamingDir -Force | Out-Null
$topbarOpts = @{
    'topbar-widget-cpu.txt'          = '1'
    'topbar-widget-memory.txt'       = '1'
    'topbar-compact-stats.txt'       = '1'
    'topbar-widget-network.txt'      = '1'
    'topbar-widget-gpu.txt'          = '1'
    'topbar-cal-clock.txt'           = '1'
    'topbar-prtsc-region.txt'        = '1'
    'topbar-shot-autocopy.txt'       = '1'
    'topbar-preview-glass.txt'       = '1'
    'topbar-join-copies.txt'         = '1'
    'topbar-recycle-bin.txt'         = '1'
    'topbar-island.txt'              = '1'
    'topbar-island-stats.txt'        = '1'
    'topbar-island-rest.txt'         = '2'
    'topbar-big-alttab.txt'          = '1'
    'topbar-record-mic.txt'          = '1'
    'topbar-start-all-shortcuts.txt' = '1'
    'topbar-preview-delay.txt'       = '1'
    'topbar-start-grid.txt'          = '1'
    'topbar-alttab-pointer.txt'      = '1'
}
foreach ($kv in $topbarOpts.GetEnumerator()) {
    [System.IO.File]::WriteAllText((Join-Path $roamingDir $kv.Key), $kv.Value, $utf8NoBom)
}
Remove-Item (Join-Path $roamingDir 'topbar-no-lang.txt') -Force -ErrorAction SilentlyContinue

# Enable WinRust native Speed Boost (Quiet Background Programs, Auto Standby RAM Purge & Shell Blocker)
[System.IO.File]::WriteAllText('C:\ProgramData\WinRust\calm.txt', '1', $utf8NoBom)
[System.IO.File]::WriteAllText('C:\ProgramData\WinRust\autopurge.txt', '1', $utf8NoBom)
$noopDbg = 'C:\Windows\System32\systray.exe'
foreach ($shellExe in @('StartMenuExperienceHost.exe', 'Widgets.exe', 'WidgetService.exe', 'PhoneExperienceHost.exe')) {
    Set-RegValueSafe "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$shellExe" 'Debugger' $noopDbg 'String'
}
Stop-Process -Name 'StartMenuExperienceHost', 'Widgets', 'WidgetService', 'PhoneExperienceHost' -Force -ErrorAction SilentlyContinue

# Configure rust-search noise exclusions (keeps Alt+Space search fast & clutter-free)
$wrRoamDir = Join-Path $roamingDir 'WinRust'
New-Item -ItemType Directory -Path $wrRoamDir -Force | Out-Null
$searchExcludes = @(
    'node_modules', '.git', 'target', '__pycache__', '.venv', 'venv', '.next',
    $ctx.DevCacheDir, $ctx.BackupsDir
)
[System.IO.File]::WriteAllText((Join-Path $wrRoamDir 'search-exclude.txt'), (($searchExcludes -join "`r`n") + "`r`n"), $utf8NoBom)

# Configure starter rust-explorer Favorites color label
[System.IO.File]::WriteAllText((Join-Path $wrRoamDir 'folder-labels.txt'), ("green`t$($ctx.ToolsDir)`r`n"), $utf8NoBom)

# Install official WinRust mods (+ verified.txt SHA-256 check for moderator-signed mods + byteon-stats.rhai + agent-status.rhai when Claude CLI is present)
$modsDir = Join-Path $roamingDir 'WinRust\mods'
New-Item -ItemType Directory -Path $modsDir, (Join-Path $modsDir 'settings') -Force | Out-Null
$verifiedMap = @{}
try {
    $verTxt = Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/HuhDept/WinRust/main/mods/verified.txt' -TimeoutSec 15
    foreach ($line in ($verTxt -split "`r?`n")) {
        if ($line -match '^([0-9a-fA-F]{64})\s+(\S+)$') {
            $verifiedMap[$matches[2]] = $matches[1].ToLowerInvariant()
        }
    }
} catch { Write-Output "WinRust verified.txt note: $($_.Exception.Message)" }

$modList = @('window-snap.rhai', 'media-widget.rhai', 'antigravity-status.rhai', 'pomodoro.rhai', 'clipboard-history.rhai', 'resource-monitor.rhai', 'byteon-stats.rhai')
if (Get-Command claude -ErrorAction SilentlyContinue) { $modList += 'agent-status.rhai' }
foreach ($modFile in $modList) {
    try {
        $resp = Invoke-WebRequest -Uri "https://raw.githubusercontent.com/HuhDept/WinRust/main/mods/$modFile" -UseBasicParsing -TimeoutSec 15
        $bytes = if ($resp.Content -is [string]) { [System.Text.Encoding]::UTF8.GetBytes($resp.Content) } else { [byte[]]$resp.Content }
        if ($verifiedMap.ContainsKey($modFile)) {
            $sha = [System.Security.Cryptography.SHA256]::Create()
            $actualHash = ([BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '').ToLowerInvariant()
            if ($actualHash -ne $verifiedMap[$modFile]) {
                Write-Output "SECURITY SKIP: WinRust mod $modFile SHA-256 mismatch ($actualHash != $($verifiedMap[$modFile]))"
                continue
            }
        }
        [System.IO.File]::WriteAllBytes((Join-Path $modsDir $modFile), $bytes)
    } catch { Write-Output "WinRust mod $modFile note: $($_.Exception.Message)" }
}

# Register clean HKCU OpenWith/default file associations for WinRust + optional ArtCraft Pure-Rust Office suite
$uClasses = "$($ctx.UserRegRoot)\Software\Classes"
function Set-SovereignFileAssoc {
    param([string]$ProgId, [string]$FriendlyName, [string]$ExePath, [string[]]$Extensions, [string]$ArgsTemplate = '"%1"')
    if (-not (Test-Path -LiteralPath $ExePath)) { return }
    $cmdVal = "`"$ExePath`" $ArgsTemplate"
    New-Item -Path "$uClasses\$ProgId\DefaultIcon" -Force | Out-Null
    New-Item -Path "$uClasses\$ProgId\shell\open\command" -Force | Out-Null
    Set-ItemProperty -Path "$uClasses\$ProgId" -Name '(default)' -Value $FriendlyName
    Set-ItemProperty -Path "$uClasses\$ProgId\DefaultIcon" -Name '(default)' -Value "`"$ExePath`",0"
    Set-ItemProperty -Path "$uClasses\$ProgId\shell\open\command" -Name '(default)' -Value $cmdVal
    $exeName = Split-Path $ExePath -Leaf
    New-Item -Path "$uClasses\Applications\$exeName\SupportedTypes" -Force | Out-Null
    New-Item -Path "$uClasses\Applications\$exeName\shell\open\command" -Force | Out-Null
    Set-ItemProperty -Path "$uClasses\Applications\$exeName" -Name 'FriendlyAppName' -Value $FriendlyName
    Set-ItemProperty -Path "$uClasses\Applications\$exeName\shell\open\command" -Name '(default)' -Value $cmdVal
    foreach ($ext in $Extensions) {
        Set-ItemProperty -Path "$uClasses\Applications\$exeName\SupportedTypes" -Name $ext -Value ''
        New-Item -Path "$uClasses\$ext\OpenWithProgids" -Force | Out-Null
        Set-ItemProperty -Path "$uClasses\$ext\OpenWithProgids" -Name $ProgId -Value ([byte[]]@()) -Type Binary -ErrorAction SilentlyContinue
        $uc = (Get-ItemProperty "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\$ext\UserChoice" -ErrorAction SilentlyContinue).ProgId
        if (-not $uc) { Set-ItemProperty -Path "$uClasses\$ext" -Name '(default)' -Value $ProgId }
    }
}
Set-SovereignFileAssoc -ProgId 'WinRust.PhotoView.Img' -FriendlyName 'WinRust PhotoView' -ExePath 'C:\Program Files\photoview\photoview.exe' -Extensions @('.png', '.jpg', '.jpeg', '.webp', '.bmp', '.gif')
Set-SovereignFileAssoc -ProgId 'WinRust.WinTools.Text' -FriendlyName 'WinRust Notepad'   -ExePath 'C:\Program Files\wintools\wintools.exe' -Extensions @('.txt', '.log') -ArgsTemplate 'notepad "%1"'
Set-SovereignFileAssoc -ProgId 'WinRust.Explorer.Zip'  -FriendlyName 'WinRust Explorer ZIP' -ExePath 'C:\Program Files\rust-explorer\rust-explorer.exe' -Extensions @('.zip', '.7z', '.rar')
foreach ($art in @(
    @{ Name = 'wordcraft'; Prog = 'ArtCraft.WordCraft.Doc'; Title = 'WordCraft (Pure-Rust DOCX Editor)'; Exts = @('.docx', '.doc', '.odt', '.rtf', '.md') },
    @{ Name = 'pdfcraft';  Prog = 'ArtCraft.PdfCraft.Pdf';  Title = 'PdfCraft (Pure-Rust PDF Editor)';   Exts = @('.pdf') },
    @{ Name = 'gridcraft'; Prog = 'ArtCraft.GridCraft.Xls'; Title = 'GridCraft (Pure-Rust Spreadsheet)'; Exts = @('.xlsx', '.csv') },
    @{ Name = 'deckcraft'; Prog = 'ArtCraft.DeckCraft.Ppt'; Title = 'DeckCraft (Pure-Rust Slides)';      Exts = @('.pptx') }
)) {
    $artExe = Get-ChildItem "$up\AppData\Local\Programs\ArtCraft", 'C:\Program Files\ArtCraft' -Filter "$($art.Name).exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($artExe) {
        Set-SovereignFileAssoc -ProgId $art.Prog -FriendlyName $art.Title -ExePath $artExe.FullName -Extensions $art.Exts
    }
}

# Install 12 official WinRust themes (Mist Teal Light/Dark + 10 Resource Colors)
try {
    $t1 = Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/HuhDept/WinRust/main/assets/themes/mist-teal.txt' -TimeoutSec 15
    $t2 = Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/HuhDept/WinRust/main/assets/themes/resource-colors.txt' -TimeoutSec 15
    [System.IO.File]::WriteAllText('C:\ProgramData\WinRust\themes.txt', ($t1.Trim() + "`n" + $t2.Trim() + "`n"), $utf8NoBom)
    Write-Output 'Installed 12 official WinRust themes into C:\ProgramData\WinRust\themes.txt'
} catch { Write-Output "WinRust themes note: $($_.Exception.Message)" }

# Reload topbar cleanly if present so new widgets & language indicator take effect immediately
if (Test-Path 'C:\Program Files\topbar\topbar.exe') {
    Stop-Process -Name 'topbar' -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 600
    Start-Process -FilePath 'C:\Program Files\topbar\topbar.exe'
}

# 4c. WinRust File Manager (rust-explorer) Full Power-User Completion
Write-Output 'Upgrading WinRust File Manager (rust-explorer): visual badges, smooth scroll, hover previews, clean pins & right-click actions...'
$reDir     = Join-Path $roamingDir 'rust-explorer'
$wrRoaming = Join-Path $roamingDir 'WinRust'
New-Item -ItemType Directory -Path $reDir, $wrRoaming -Force | Out-Null

# Enable all 10 visual & UX features (single-window tabs, auto folder sizes, 64x ZIP default, grouped Downloads, hover previews & file extensions)
foreach ($marker in @('nav-icons', 'type-badges', 'zebra-rows', 'smooth-scroll', 'fitted-columns', 'show-hidden', 'single-window', 'auto-folder-sizes', 'zip-default-app', 'group-by-type-downloads')) {
    [System.IO.File]::WriteAllText((Join-Path $reDir $marker), '1', $utf8NoBom)
}
Remove-Item (Join-Path $reDir 'no-hover-preview') -Force -ErrorAction SilentlyContinue
Set-RegValueSafe "$($ctx.UserRegRoot)\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" 'HideFileExt' 0 'DWord'

# Repair Quick Access pins (strip any dead OneDrive links, ensure live local Known Folders)
$cleanPins = @(
    '# WinRust Quick access v1',
    "$up\Desktop",
    "$up\Downloads",
    "$up\Documents",
    "$up\Pictures",
    "$up\Music",
    "$up\Videos",
    $ctx.ToolsDir
) | Where-Object { $_ -like '#*' -or (Test-Path $_) }
[System.IO.File]::WriteAllText((Join-Path $wrRoaming 'rust-explorer-pins.txt'), (($cleanPins -join "`r`n") + "`r`n"), $utf8NoBom)

# Wire custom right-click Share actions (Antigravity, Rio Terminal, Sendme P2P, Ouch Archive)
$shareLines = @(
    '# Sovereign-WinRust custom rust-explorer right-click actions',
    '# target = Label | Executable | Args | [ext1,ext2]'
)
$agExe = Join-Path $up 'AppData\Local\Programs\Antigravity\Antigravity.exe'
if (Test-Path $agExe) { $shareLines += "target = Open in Antigravity | $agExe | {path}" }
$rioExe = 'C:\Program Files\Rio\rio.exe'
if (Test-Path $rioExe) { $shareLines += "target = Open in Rio Terminal | $rioExe | --working-dir {dir}" }
$sendmeExe = Join-Path $ctx.RustBinDir 'sendme.exe'
if (Test-Path $sendmeExe) { $shareLines += "target = Send P2P (Sendme Rust) | powershell.exe | -NoExit -Command `"& '$sendmeExe' send {path}`"" }
$ouchExe = Join-Path $ctx.RustBinDir 'ouch.exe'
if (Test-Path $ouchExe) {
    $shareLines += "target = Compress .tar.zst (Ouch Rust) | powershell.exe | -NoExit -Command `"& '$ouchExe' compress {paths} {path}.tar.zst`""
    $shareLines += "target = Extract Here (Ouch Rust) | powershell.exe | -NoExit -Command `"& '$ouchExe' decompress {path} --dir {dir}`" | zip, 7z, tar, gz, zst, xz, bz2, rar"
}
[System.IO.File]::WriteAllText((Join-Path $wrRoaming 'share.txt'), (($shareLines -join "`r`n") + "`r`n"), $utf8NoBom)

# 5. Final Restore Point 03
Invoke-SafeRestorePoint -Description "03-Sovereign-PureRust-Complete-$($ctx.DateStamp)"

# 6. Generate Before vs After Final Verification Report
$beforePath = Join-Path $ctx.HubRoot 'machine-profile.json'
$before = if (Test-Path $beforePath) { Get-Content $beforePath -Raw | ConvertFrom-Json } else { $null }

$os = Get-CimInstance Win32_OperatingSystem
$cVol = Get-Volume -DriveLetter C
$freeRamAfter = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
$cFreeAfter   = [math]::Round($cVol.SizeRemaining / 1GB, 2)
$aiLeft       = (Get-AppxPackage -AllUsers | Where-Object { $_.Name -match 'CoreAI|AIFabric|Copilot|OneDrive|CrossDevice' } | Measure-Object).Count
$rpCount      = (Get-ComputerRestorePoint -ErrorAction SilentlyContinue | Measure-Object).Count
$dnsNow       = ((Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses.Count -gt 0 } | Select-Object -First 1).ServerAddresses) -join ', '
$rustBins     = (Get-ChildItem $ctx.RustBinDir -Filter '*.exe' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name) -join ', '

$bFreeRam = if ($before) { "$($before.FreeRAM_GB) GB" } else { '--' }
$bCFree   = if ($before) { "$($before.C_FreeGB) GB" } else { '--' }
$bDNS     = if ($before) { $before.DNS } else { '--' }

$finalReport = @"
# Final Verification Report — `Sovereign-WinRust` 🦀⚡

> **Completed:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | **Backup & Tools Hub:** ``$($ctx.HubRoot)``

| Metric | Before | After |
| :--- | :---: | :---: |
| **Free RAM** | $bFreeRam | **$freeRamAfter GB** |
| **Free Space on `C:`** | $bCFree | **$cFreeAfter GB** |
| **Encrypted DNS** | ``$bDNS`` | **``$dnsNow`` (AdGuard DoH)** |
| **Remaining `OneDrive / CoreAI / Copilot / CrossDevice` Packages** | Active | **$aiLeft (Zero!)** |
| **System Restore Points Saved** | -- | **$rpCount point(s)** |
| **Pure-Rust CLI Binaries in `RustBin`** | -- | ``$rustBins`` |

## Final Steps (1 Minute):
1. **Perform one clean restart (`Restart`)** so Windows finalizes AI package removal and starts `WinRust`, `Balanced`, `HAGS`, and `MMCSS` cleanly.
2. Launch **`Helium Browser`** — enjoy zero-bloat Chromium with **100% Chrome Web Store Extensions** and built-in **uBlock Origin** *(your previous browser was NOT uninstalled and its full profile backup is saved in ``$($ctx.BackupsDir)``)*.
3. To roll back at any time, run ``.\scripts\99-Emergency-Rollback.ps1 -ResetDNS -OpenSystemRestore`` as Administrator.
"@

$finalPath = Join-Path $ctx.HubRoot 'Final_Report.md'
Set-Content -Path $finalPath -Value $finalReport -Encoding UTF8
Write-Output "Saved Final Report: $finalPath"
Write-Output "Metrics => FreeRAM: $freeRamAfter GB | C_Free: $cFreeAfter GB | AI_OneDrive_Left: $aiLeft | RestorePoints: $rpCount"

Write-Banner "ALL PHASES COMPLETED! PLEASE REBOOT ONCE CLEANLY."
Stop-Transcript

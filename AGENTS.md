# Autonomous AI Agent Playbook — Sovereign-WinRust

> **Mandatory Operating Protocol for ALL AI Coding Agents** (`Antigravity`, `OpenCode`, `Claude Code`, `Codex`, `Cursor`, `Windsurf`, `Gemini CLI`).

## 1. Mission & Language Rules
- **Repository & Communication Language:** **100% English** — keep all code, commits, documentation, machine audits, tailored plans, progress updates, and final Before/After verification reports in clear, concise **English**.
- **Core Goal:** Transform ANY Windows 10/11 laptop or desktop into an ultra-clean, zero-bloat, **WinRust-First, Zero-Overlap 100% Pure-Rust Sovereign Workstation** (`WinRust` + Zero-Duplicate Pure-Rust stack + `Helium` Chromium browser) **without formatting**, **without losing any personal files or OneDrive-redirected files**, and **without losing browser/WhatsApp Web sessions**.

---

## 2. Strict Autonomous Execution Sequence

Whenever a user drops this repository into you and asks to clean, optimize, or transform their laptop, follow these exact phases in order:

### Phase 0: Mandatory Pre-Flight Forensic Audit (Read-Only)
1. Run `.\scripts\01-Audit-Machine.ps1` (no Admin required for initial audit).
2. Read the generated `machine-profile.json` and `Audit_Report.md` (path printed by the script).
3. **Present a concise English diagnostic summary to the user** covering:
   - Hardware (Manufacturer/Model, CPU, GPU, RAM total/free, Disks `C:`/`D:` free space, Windows version/build).
   - Detected RAM hogs & OEM bloat (e.g., `Huawei PC Manager`, `ASUS Armoury Crate`, `Lenovo Vantage`, `OneDrive`, `msedgewebview2`, `SearchHost`, `CrossDeviceResume`).
   - Detected OneDrive folder redirection (`Desktop`/`Documents`/`Pictures` file counts) and detected browser profiles (Chrome/Edge/Brave/Firefox).
   - Recommended profile (`Full`, `Full + Automation`, or `Gaming`) and OEM strategy (e.g., Huawei -> verify `HwChargeCli` on BIOS before removing PC Manager; ASUS -> `G-Helper`; Lenovo -> `LenovoLegionToolkit`).
4. **If the user already explicitly asked you to run everything autonomously without interruption**, proceed straight to Phase 1 using the safest intelligent defaults (`-Profile Full`, preserving personal/peripheral apps unless explicitly requested). Otherwise, confirm the plan briefly first.

### Phase 1: Elevation & Zero-Loss Safety Shield
- Ensure `gsudo` is available (install via `winget install -e --id gerardog.gsudo --silent` if missing) or run PowerShell elevated as Administrator.
- Run `.\scripts\02-Backup-And-Safety.ps1` elevated:
  - Auto-selects the best backup hub (largest secondary NTFS drive with >=20 GB free, e.g. `D:\SovereignHub`, otherwise `C:\SovereignHub`).
  - Enables System Protection on `C:` (10% shadow storage) and creates **Restore Point 01**.
  - Exports `Winlogon`, `Image File Execution Options (IFEO)`, and `Startup` registry hives.
  - Backs up ALL detected Chromium/Firefox browser profiles (excluding disposable cache folders, preserving 100% of IndexedDB/WhatsApp Web sessions/cookies/extensions!) and exports `winget` apps.
  - **HARD RULE:** NEVER uninstall the user's existing Chrome/Edge/Firefox browser! Keep it intact alongside `Helium Browser`.

### Phase 2: Zero-Loss OneDrive Rescue & Root Eradication
- Run `.\scripts\03-Rescue-And-Eradicate-OneDrive.ps1` elevated:
  - Stops `OneDrive*` processes.
  - Safely moves ALL files out of `%USERPROFILE%\OneDrive\{Desktop,Documents,Pictures,Music,Videos,Attachments}` to local `%USERPROFILE%\{Desktop,Documents,Pictures,Music,Videos}` with zero overwrite loss.
  - Repoints `User Shell Folders` and `Shell Folders` registry values to local paths.
  - **SAFETY GATE:** Verifies `0` real user files remain inside `%USERPROFILE%\OneDrive` before deleting the folder.
  - Uninstalls `OneDriveSetup.exe`, removes `Microsoft.OneDriveSync`, wipes `OneDriveSetup` from `HKU\S-1-5-19`, `HKU\S-1-5-20`, and `C:\Users\Default\NTUSER.DAT`, disables all `OneDrive*` scheduled tasks, and enforces permanent GPO block (`DisableFileSyncNGSC = 1`).

### Phase 3: OS Repair, Deep AI/Telemetry Purge, OEM Cutover & Kernel/DNS Tuning
- Run `.\scripts\04-Core-Repair-Debloat-AI-Purge.ps1` elevated:
  - Runs `DISM /RestoreHealth`, `sfc /scannow`, `DISM /StartComponentCleanup`, and cleans `SoftwareDistribution\Download` & `Temp`.
  - Runs **`zoicware/RemoveWindowsAI`** via Windows PowerShell 5.1 (`-nonInteractive -backupMode`) using safe AI-stripping options while **STRICTLY KEEPING Windows Defender (`DisableDefenderAI` excluded) and NPU hardware (`DisableNPUDevice` excluded)**.
  - Disables `CDPSvc`, `CDPUserSvc*`, `DiagTrack`, `dmwappushservice`, `MapsBroker`, `RetailDemo`, `SysMain`, `edgeupdate`, `edgeupdatem` (keeps `Edge WebView2 Runtime`!), disables telemetry/Xbox scheduled tasks (unless `-Profile Gaming`), and blocks `winrust.com` in `hosts`.
  - **Dynamic OEM Handling:**
    - If `Manufacturer -match 'HUAWEI'`: downloads `Castaman/HwCharge`, tests `HwChargeCli.exe set 75 80` on the live BIOS; **ONLY if exit code == 0**, registers `SYSTEM` scheduled task `HwCharge-BatteryLimit-80` and removes `Huawei PC Manager` while preserving `HW_OSDServer`, `HWDisplayService`, `HWVEAudioService`, `LCD_Service`, and `HuaweiThpService`.
    - If `Manufacturer -match 'ASUS'`: downloads `seerge/g-helper` portable into `<Hub>\Tools\G-Helper`.
    - If `Manufacturer -match 'LENOVO'`: downloads `BartoszCichecki/LenovoLegionToolkit` portable into `<Hub>\Tools\LenovoLegionToolkit`.
  - Configures `Balanced` power plan (optimal for modern Intel Thread Director / AMD Ryzen), `HAGS = 2`, `Developer Mode = 1`, `LongPathsEnabled = 1`, NTFS speed (`disablelastaccess = 1`, `disable8dot3 = 1`), safe `MMCSS` (`SystemResponsiveness = 0`, `GPU Priority = 8`, `High`), encrypted **AdGuard DoH DNS** (`94.140.14.14` / `94.140.15.15`) on active adapters, and creates **Restore Point 02 (Pre-WinRust)**.

### Phase 4: WinRust-First, Zero-Overlap 100% Pure-Rust Stack + Helium Browser
- Run `.\scripts\05-Install-PureRust-Stack.ps1` elevated (plus user-scope pass):
  - **STRICT RULE — WinRust-First & Zero Duplicates:**
    - Anything bundled with `WinRust` (`rust-explorer`, `rtaskmgr-win32`, `rust-search`, `topbar`, `wiztree`/WinRust Disk, `photoview`, `rust-settings`, `rust-shortcuts`, `wintools`) takes absolute priority — NEVER install duplicate file managers (`RustyFiles`, `Yazi`), duplicate task managers (`Argus`, `bottom`), duplicate GUI disk maps (`WizTree` Delphi), duplicate photo viewers (`Oculante`), duplicate shells (`Nushell`), duplicate uninstallers (`RBU`, `BCUninstaller` — covered by `Altair App Store`), duplicate HTTP clients (`ATAC`, `Hurl`), or extra code editors (`Zed` — opt-in only via `-IncludeZed` since users already use AI IDEs + WinRust Notepad).
    - **ONLY Pure-Rust tools** — NEVER install Electron (`Twinkle Tray`), heavy C#/.NET (`UniGetUI`, `DevToys`, `BCUninstaller`), JVM (`AB Download Manager`), Python (`BleachBit`, `mitmproxy`), or Go (`lazygit`, `restic`, `Syncthing`) bloat!
  - Downloads latest official **`HuhDept/WinRust`** from GitHub Releases, verifies SHA-256 against `manifest.txt`, adds targeted Defender exclusions for official WinRust install paths, installs core + `rust-explorer` + `wintools` + `debloat` + `purge`, disables `WSearch`, and saves **`fursonek/smooth`** strictly as an emergency standby file in `<Hub>\Backups\PlanB_Smooth`.
  - Installs prerequisites (`PowerShell 7`, `Git`) and the Zero-Overlap Pure-Rust suite (Dual Complementary Stores + 1 tool per remaining gap): **`Altair App Store`** (all Windows apps + Clean Uninstall Quarantine & Orphan Cleanup, SHA-256 verified), **`Rustyard`** (Rust discovery `oxidize` + MCP Server, SHA-256 verified), `Krokiet`, `Sniffnet`, `rustic`, `ouch`, `sendme`, `Rio` + `Starship` + `JetBrainsMono Nerd Font`, `eza`, `fd`, `ripgrep`, `bat`, `zoxide`, `Atuin`, `delta`, `gitui`, `tealdeer` (`tldr` cache auto-primed), `dua-cli`, `Trippy`, `Yaak`, `xh`, `mise`, `uv`, `topgrade`, `Espanso`, `PasteBar`, and `CC-Switch` (plus optional Pure-Rust `skim` via `-UseSkim`).
  - Installs **`Helium Browser`** (`ImputNet.Helium` — zero-bloat Ungoogled Chromium with 100% Chrome Web Store Extensions & built-in uBlock Origin). Only install `Zen Browser` (with `policies.json`) if `-IncludeZen` is requested, and `Zed` only if `-IncludeZed` is requested.
  - If `-IncludeBlood` is set: downloads latest official `anomalyco/blood` Windows x64 archive, verifies SHA-256 against `SHA256SUMS.txt`, extracts to `<Hub>\DevCache\blood`, sets `BLOOD_HOME`, and exposes `blood.exe` on User PATH. Use Blood (`caps: []`) for pure logic, formal policy specs (`blood/sovereign-policy/`), and rapid AI-generated CLIs; keep audited crypto, TLS, DPAPI secrets, and Win32 OS shell (`WinRust`) in Rust.
  - If `-IncludeAutomation` is set: redirects `PLAYWRIGHT_BROWSERS_PATH`, `UV_CACHE_DIR`, `npm_config_cache`, `CARGO_HOME`, and `CAMOUFOX_CACHE_DIR` to `<Hub>\DevCache` and installs `@playwright/mcp`, `patchright` (with Chromium), and `camoufox`.

### Phase 5: Shell, WinRust Taskbar/Explorer/Language Wiring, Final Restore Point & Audit
- Run `.\scripts\06-Configure-Shell-And-Verify.ps1`:
  - Wires `PowerShell 7` `$PROFILE` (`Starship`, `zoxide`, `eza`, `xh`, `mise`), `Rio` OLED config, `Git Delta`, `Espanso` starter snippets, `topgrade.toml`, and clean `User PATH`.
  - Configures **WinRust Taskbar (`topbar`)** with live compact CPU/RAM, GPU, Network speed widgets, Calendar live seconds clock, `PrtSc` region capture + auto-copy, glass previews, Recycle Bin button, **12 official WinRust themes** (`Mist Teal` + `Resource Colors`), and **all 6 official verified mods** (`window-snap.rhai`, `media-widget.rhai`, `antigravity-status.rhai`, `pomodoro.rhai`, `clipboard-history.rhai`, `resource-monitor.rhai`).
  - Upgrades **WinRust File Manager (`rust-explorer`)**: repairs dead OneDrive pins in `rust-explorer-pins.txt`, enables `nav-icons`, `type-badges`, `zebra-rows`, `smooth-scroll`, `fitted-columns`, `show-hidden`, hover previews, `HideFileExt = 0`, and wires right-click `share.txt` actions (Antigravity, Rio Terminal, Sendme P2P, Ouch compress/extract).
  - Fixes **multi-language keyboard switching**: sets `Alt+Shift` (`Language Hotkey = 1`) and `Ctrl+Shift` (`Layout Hotkey = 2`) alongside WinRust's native `Win+Space`, keeps the clickable taskbar language indicator visible, and sets WinRust UI language (`-WinRustLang`, default `en`).
  - Creates **Restore Point 03 (Final Sovereign)**.
  - Generates a **Before vs After Verification Report (`Final_Report.md`)** comparing RAM, `C:` free space, `OneDrive/AI` count (`0`), active `WinRust` components, and all installed Rust binaries.
  - Instructs the user to perform **one clean restart**, and reminds them of `.\scripts\99-Emergency-Rollback.ps1`.

### Phase 6: High-Hz Display, Oxid Liquid Glass UI, Native OLED Wallpaper & Dynamic Desktop Fences
- Run `.\scripts\07-Desktop-Visuals-And-Display.ps1`:
  - Automatically upgrades the primary display to its highest supported native refresh rate (e.g., `60Hz -> 120Hz/144Hz`, unless `-KeepRefreshRate` is passed).
  - Applies **`Oxid` (Liquid Glass GPU Dock)** as the default WinRust visual style (`-WinRustStyle`) with dock space reservation (`topbar-dock-space.txt = 1`).
  - Cleans ONLY dead/broken `.lnk` desktop shortcuts whose target executable is missing (never touching valid apps or personal folders).
  - Procedurally generates a native-resolution True-OLED Liquid Glass wallpaper (`PNG` + 24-bit `BMP` synced to `%LOCALAPPDATA%\rs-shell\wallpaper.bmp`), unless `-SkipWallpaper` is passed.
  - Dynamically generates DPI-aware frosted-glass WinRust **Desktop Fences** (`%APPDATA%\WinRust\fences.txt`) grouping existing apps, folders, and notes plus live `Downloads` & `Tools` mirrors, unless `-SkipFences` is passed.
  - Reloads `topbar.exe` and `rs-shell.exe` cleanly detached via `Win32_Process` so the full desktop transformation renders immediately.

### Phase 7: Day-2 Maintenance, PATH Hygiene & Zero-Remnant Cleanup (On-Demand)
- Run `.\scripts\08-Maintenance-And-Hygiene.ps1` (or `.\Invoke-SovereignSetup.ps1 -MaintenanceOnly`) anytime:
  - Deduplicates and prunes dead/stale versioned WinGet folders from `User PATH`.
  - Detects and removes duplicate Per-User vs System-wide toolchains (e.g. duplicate Per-User `Google Cloud SDK` shadowing System install) while preserving `%APPDATA%` credentials.
  - Supports targeted root purge (`-PurgeApps @('CapCut')`) for stubborn orphaned Uninstall registry keys, protocol handlers, Start Menu folders, and `AppData` caches.
  - Runs unified upgrades (`-UpgradeAll`) across WinGet, global `npm`, native `gcloud components update`, and `tldr --update` with strict SHA-256 verification and `-DryRun` preview support.

---

## 3. Non-Negotiable Safety Guardrails for Agents
1. **NEVER** download `WinRust` from `winrust.com` or any mirror — ONLY `github.com/HuhDept/WinRust/releases`.
2. **NEVER** disable Windows Defender real-time protection, UAC, SmartScreen, or CPU mitigations.
3. **NEVER** delete `C:\Users\<user>\OneDrive` until file migration succeeds with `0` real user files remaining.
4. **NEVER** uninstall the user's original Chrome/Edge/Firefox browser or delete personal documents/projects.
5. **NEVER** hardcode local usernames, SIDs, or drive letter `D:` — ALWAYS use `scripts/00-Common.ps1` dynamic discovery.
6. **ALWAYS** verify script exit codes and inspect logs in `<Hub>\Logs\` before claiming completion.

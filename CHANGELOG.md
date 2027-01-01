# Changelog

All notable changes to **Sovereign-WinRust** are documented here.

## [v2.4.0] - 2027-01-01

### Added & Fixed
- **Single-Binary Blood Headless Browser + MCP (`-IncludeBloodBrowser`):**
  - Installs SHA-256 verified `context-dot-dev/blood-browser` (`blood-browser-windows-x64.exe`, zero Chromium inside) into `<Hub>\Tools\RustBin\blood-browser.exe`, with automatic SHA-256 verified upgrades in `scripts/08-Maintenance-And-Hygiene.ps1 -UpgradeAll`.
- **Official Blood Agent Skill Auto-Sync & `BloodBin` PATH Support:**
  - `-IncludeBlood` now automatically syncs `share/blood/skill/` (`SKILL.md`, `std.sig`, `pkg.sig`) into `%USERPROFILE%\.agents\skills\blood\`.
  - Phase 5 (`06-Configure-Shell-And-Verify.ps1`) automatically wires `<Hub>\Tools\BloodBin` onto the clean deduplicated User PATH when present.
- **Topgrade v18 Config Compatibility:**
  - Replaced deprecated `no_retry = true` with `ask_retry = false` in `config/topgrade.toml`.

## [v2.3.0] - 2027-01-01

### Added
- **First-Class Blood (`anomalyco/blood` `v0.0.30+`) Toolchain Integration (`-IncludeBlood`):**
  - Installs the latest official `anomalyco/blood` Windows x64 archive with strict `SHA256SUMS.txt` verification into `<Hub>\DevCache\blood`, sets `BLOOD_HOME`, and wires `<Hub>\DevCache\blood\bin` into the deduplicated User `PATH`.
  - Added automatic SHA-256 verified Blood upgrades to `scripts/08-Maintenance-And-Hygiene.ps1 -UpgradeAll` and Blood/WinRust version detection to `scripts/01-Audit-Machine.ps1`.
- **Formal Blood Policy Verifier (`blood/sovereign-policy/`):**
  - New `caps: []` Blood `v0.0.30` workspace using `@sealed` types to formally verify Zero-Overlap WinRust-First ownership, OneDrive `0`-file rescue gates, official GitHub + SHA-256 supply-chain rules, and the Blood-vs-Rust architectural boundary (pure logic/specs/CLIs in Blood; audited Win32 shell/crypto/TLS in Rust).
- **WinRust `v0.9.1+` & Signed Mod Catalog Upgrades:**
  - Added `caelestia` to `-WinRustStyle` (15 styles supported).
  - Updated `scripts/06-Configure-Shell-And-Verify.ps1` to verify moderator-signed WinRust mods (`resource-monitor.rhai`, `agent-status.rhai`) against upstream `mods/verified.txt` SHA-256 hashes and install the new **`byteon-stats.rhai`** taskbar/Dynamic Island telemetry mod.
  - Added automatic pruning of stale `%APPDATA%\WinRust\selfhang-*.dmp` crash dumps to Day-2 maintenance.

## [v2.2.0] - 2026-12-28

### Added
- **Optional 100% Pure-Rust Office & PDF Suite (`-IncludeOffice`):**
  - Installs **`ArtCraft.WordCraft`** (`.docx`/`.doc`/`.odt`/`.rtf`/`.md`), **`ArtCraft.PdfCraft`** (`.pdf`), **`ArtCraft.GridCraft`** (`.xlsx`/`.csv`), and **`ArtCraft.DeckCraft`** (`.pptx`) via WinGet with zero Electron/telemetry.
- **Clean `HKCU` File Associations & Open-With Integration (`scripts/06-Configure-Shell-And-Verify.ps1`):**
  - Registers `WordCraft`, `PdfCraft`, `GridCraft`, `DeckCraft`, `WinRust PhotoView`, `WinRust Notepad`, and `rust-explorer` ZIP/7z/RAR handlers automatically (setting direct defaults wherever Windows 11 `UserChoice` permits).
- **Verified Claude Code Status Mod Auto-Install:**
  - Automatically installs the moderator-signed **`agent-status.rhai`** WinRust mod when the `claude` CLI is detected.

## [v2.1.0] - 2026-12-27

### Added
- **Phase 7 Day-2 Maintenance & Zero-Remnant Hygiene (`scripts/08-Maintenance-And-Hygiene.ps1` + `-MaintenanceOnly`):**
  - **Automatic User PATH Hygiene:** Deduplicates entries and prunes non-existent / stale versioned WinGet folders (such as old `ripgrep` or `ffmpeg` portable folders left behind after upgrades). Also wired automatically into Phase 5 (`06-Configure-Shell-And-Verify.ps1`).
  - **Duplicate Toolchain Deduplicator:** Automatically detects and removes duplicate Per-User installations shadowing System-wide toolchains (e.g., duplicate Per-User `Google Cloud SDK`, reclaiming `650+ MB`) while preserving `%APPDATA%` auth/configs.
  - **Orphaned App Root Purger (`-PurgeApps`):** Cleans stubborn apps whose `HKCU\...\Uninstall` entries, protocol handlers, Start Menu shortcuts, or `AppData` caches survive standard uninstallers (e.g. `CapCut`), with full `-DryRun` preview support.
  - **Unified Zero-Pending Updater (`-UpgradeAll`):** Updates WinGet, global `npm` CLIs, native `gcloud components`, and `tealdeer` (`tldr`) cache while strictly preserving SHA-256 hash verification.
- **Expanded Pure-Rust Terminal CLI Stack (`scripts/05-Install-PureRust-Stack.ps1`):**
  - Added **`gitui`** (`StephanDilly.gitui`, replaces Go `lazygit`), **`tealdeer`** (`dbrgn.tealdeer`, auto-primed offline `tldr` cache), **`dua-cli`** (`Byron.dua-cli`, interactive terminal disk cleaner), and **`Trippy`** (`FujiApple.Trippy`, live network traceroute TUI).
  - Added opt-in **`-UseSkim`** switch to install Pure-Rust **`skim`** (`skim-rs/skim`, native Windows MSVC `sk.exe`) as an alternative to Go `fzf`.

## [v2.0.0] - 2026-12-26

### Added
- **1-Line Remote Bootstrapper (`get.ps1`):** Enables instant `irm ".../get.ps1" | iex` execution with interactive mode selection and `$env:SOVEREIGN_ARGS` automation support.
- **Live GitHub Pages Landing Site (`docs/index.html`):** Dark OLED Liquid Glass showcase with 1-click copy buttons for both PowerShell and AI agent prompts.
- **Brand & Visual Assets (`docs/assets/`):** Custom vector `logo.svg`, `1280x640` Open Graph `social-preview.png`, and `1600x900` sanitized `hero-showcase.png`.
- **100% GitHub Community Health & Release Automation:** Added `CODE_OF_CONDUCT.md`, `.github/dependabot.yml`, `.github/workflows/release.yml` (auto-packages `ZIP` + `SHA256SUMS.txt` on every release tag), `docs/LAUNCH_KIT.md`, real hardware Benchmarks table, competitor Comparison Matrix, FAQ, and Star History in `README.md`.

## [v1.6.0] - 2026-12-26

### Added & Fixed
- **Full `rust-explorer` Power Upgrades:** Enabled `single-window` (all folders open as tabs inside one window), `auto-folder-sizes` (live real folder sizes in the Size column), `zip-default-app` (64x faster native Rust ZIP handler), and `group-by-type-downloads` (auto-groups `Downloads` by file category).
- **3-Finger Precision Touchpad Gestures:** Configured native Windows Precision Touchpad + WinRust `topbar` integration for Left/Right = Switch Apps, Up = Task View, Down = Show Desktop.
- **Oxid Dock Visual Polish:** Adjusted `glass.txt` dock height to `dock=2` (`42px`) so stacked compact `CPU / RAM` telemetry pills render crisply with zero vertical clipping.

## [v1.5.0] - 2026-12-26

### Added
- **Full WinRust Ecosystem Activation:**
  - **Tuned `Oxid` Liquid Glass Shader (`glass.txt`):** Floating Liquid Glass pill (`float=1`, `liquid=1`, `clarity=45`, `tint=28`, `round=75`, live seconds, Mod Store in Start) + fast previews (`topbar-preview-delay=1`), Start tile grid (`topbar-start-grid=1`), pointer-aware Alt+Tab, hidden redundant desktop Recycle Bin (`desktop-bin-hidden.txt`), and modern themed right-click icon menus (`desktop-menu-theme.txt`).
  - **All 6 Official Verified WinRust Mods:** `window-snap.rhai`, `media-widget.rhai`, `antigravity-status.rhai` (auto-wired with live Antigravity status plugin when Antigravity is detected), `pomodoro.rhai`, `clipboard-history.rhai`, and `resource-monitor.rhai`.
  - **Native Desktop Background Quick-Menus (`%LOCALAPPDATA%\WinRust\desktop-menu.d\`):** Zero-registry right-click menus for `AI & Dev`, `Pure-Rust Tools`, and `Sovereign System` (plus clean `Open in Antigravity` & `Open in Rio Terminal` folder menus).

## [v1.4.0] - 2026-12-26

### Added
- **Phase 6 (`scripts/07-Desktop-Visuals-And-Display.ps1`) — Complete Visual & Display Transformation:**
  - **Auto High-Hz Display Upgrade:** Automatically detects and switches the primary display to its maximum native refresh rate (e.g., `60Hz -> 120Hz/144Hz/240Hz`; opt-out via `-KeepRefreshRate`).
  - **`Oxid` Liquid Glass Default Style:** Configures `WinRust` `oxid` GPU Liquid Glass dock + `topbar-dock-space.txt` by default (customizable across 14 styles via `-WinRustStyle`).
  - **Procedural Native-Resolution OLED Liquid Glass Wallpaper:** Generates a zero-dependency native-resolution `PNG` + 24-bit `BMP` (`%LOCALAPPDATA%\rs-shell\wallpaper.bmp`) synced to Windows and `rs-shell` (opt-out via `-SkipWallpaper`).
  - **Dynamic Frosted-Glass Desktop Fences:** Automatically organizes any machine's desktop items into DPI-aware `WinRust` tabbed fences (`Apps & Browsers`, `Projects & Folders`, `Files & Notes`, plus live `Downloads` & `Tools` mirrors) without moving or deleting a single user file (opt-out via `-SkipFences`).
  - **Dead Desktop Shortcut Cleaner & Detached Shell Reload:** Removes broken `.lnk` targets cleanly and relaunches `topbar.exe` & `rs-shell.exe` detached via `Win32_Process` so desktop visuals render immediately without blank-screen exit glitches.
- **Targeted Defender Exclusions:** Scopes exclusions strictly to verified `WinRust`, `DevCache`, and `Tools` folders (never full drives).

## [v1.3.0] - 2026-12-26

### Added
- **WinRust Dynamic Island & Native Speed Boost:** Enabled `topbar-island` (with live clock/stats pill), `topbar-big-alttab`, `topbar-record-mic`, `topbar-start-all-shortcuts`, native WinRust Speed switches (`Calm` quiet background apps, `MemAuto` automatic standby RAM purge, and reversible `Shell Blocker` for legacy Start/Widgets/PhoneLink processes), `rust-search` noise exclusions (`search-exclude.txt`), and starter `folder-labels.txt`.
- **Windows 11 Native Sudo & Deeper Telemetry Cleanup:** Automatically enables inline Windows Native Sudo (`sudo config --enable normal`) and disables `SustainabilityTelemetry` and `StartOobeAppsScanAfterUpdate`.
- **Enhanced Emergency Rollback:** `99-Emergency-Rollback.ps1` now also cleanly reverses the WinRust Shell Blocker IFEO entries and Speed boost markers.

## [v1.2.0] - 2026-12-26

### Changed
- **100% Full-English Repository & User Experience:** Standardized all documentation, AI agent playbooks (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, Copilot instructions), starter snippets, generated reports (`Audit_Report.md`, `Final_Report.md`), and `docs/QUICK_START.md` into clean, international English.

## [v1.1.0] - 2026-12-26

### Changed & Added
- **Default Browser Switched to `Helium Browser` (`ImputNet.Helium`):** Zero-bloat Ungoogled Chromium with **100% Chrome Web Store Extensions** support and built-in `uBlock Origin` (`Zen Browser` remains available via `-IncludeZen`).
- **Complete `WinRust rust-explorer` Upgrade:** Automatically strips dead OneDrive Quick Access pins in `rust-explorer-pins.txt`, enables `nav-icons`, `type-badges`, `zebra-rows`, `smooth-scroll`, `fitted-columns`, `show-hidden`, hover previews, and `HideFileExt = 0`, and wires custom right-click `share.txt` actions (**Open in Antigravity**, **Open in Rio Terminal**, **Send P2P via Sendme**, **Compress `.tar.zst` / Extract via Ouch**).

## [v1.0.0] - 2026-12-26

### Added
- **Universal AI Agent Autonomous Playbook:** Native instructions for Antigravity, OpenCode, Claude Code, Codex, Cursor, Windsurf, Gemini CLI, and GitHub Copilot (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`).
- **Zero-Loss Safety & Recovery Engine:** Automatic System Restore Points (01/02/03), Registry hive backups (`Winlogon`, `IFEO`, `Startup`), zero-loss Chromium/Firefox browser profile backups (preserving WhatsApp Web IndexedDB), and 3-tier `99-Emergency-Rollback.ps1` (`-ResetDNS`, `-OpenSystemRestore`).
- **OneDrive File Rescue & Root Eradication:** Safe Known Folder migration (`Desktop`, `Documents`, `Pictures`, `Music`, `Videos`, `Attachments`) with a `0`-file safety gate before root uninstall and permanent GPO block.
- **OS Repair, AI Purge & Smart OEM Cutover:** `DISM`/`SFC`/`WinSxS` cleanup, `zoicware/RemoveWindowsAI` (strictly invoked via Windows PowerShell 5.1, keeping Defender & NPU), dynamic OEM detection (**Huawei -> `HwCharge` 75-80% BIOS task**, **ASUS -> `G-Helper`**, **Lenovo -> `LenovoLegionToolkit`**), encrypted **AdGuard DoH DNS**, and safe `MMCSS`/`HAGS`/`Balanced`/`Developer Mode` tuning.
- **WinRust-First, Zero-Overlap 100% Pure-Rust Stack:**
  - `HuhDept/WinRust` (SHA-256 verified) with absolute priority over all built-in shell/desktop modules + Plan B `fursonek/smooth` standby.
  - Dual Complementary Pure-Rust App Stores: **`Altair App Store`** (Rust + GPUI, SHA-256 verified, all Windows apps + clean uninstall/orphan cleanup) + **`Rustyard`** (Rust + Iced, SHA-256 verified, `oxidize` + MCP server).
  - Non-overlapping Pure-Rust suite: `Krokiet`, `Sniffnet`, `rustic`, `ouch`, `sendme`, `Rio` OLED + `PowerShell 7` + `Starship` + `JetBrainsMono Nerd Font`, `Git` + `delta`, `eza`, `fd`, `ripgrep`, `bat`, `zoxide`, `Atuin`, `Yaak`, `xh`, `mise`, `uv`, `topgrade`, `Espanso`, `PasteBar`, `CC-Switch`.
- **WinRust Taskbar (`topbar`) & Multi-Language Keyboard Polish:** 11 live telemetry & productivity widgets (compact CPU/RAM, GPU, Network speed, Calendar live seconds clock, `PrtSc` region snip + auto-copy, glass previews, Recycle Bin), guaranteed `Alt+Shift` / `Ctrl+Shift` / `Win+Space` + visible taskbar switcher, 3 official verified mods (`window-snap`, `media-widget`, `antigravity-status`), and 12 official WinRust themes (`Mist Teal` + `Resource Colors`).
- **GitHub Actions CI:** Automated Windows PowerShell AST parser, `PSScriptAnalyzer`, JSON/privacy leak checks, and live `-AuditOnly` integration test on `windows-latest`.

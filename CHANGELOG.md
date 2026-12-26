# Changelog

All notable changes to **Sovereign-WinRust** are documented here.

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

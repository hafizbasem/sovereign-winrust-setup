<div align="center">

# Sovereign-WinRust 🦀⚡

**Autonomous, Zero-Format, WinRust-First 100% Pure-Rust Windows 10/11 Transformation & Hardening Suite**  
*Built for Humans and AI Coding Agents (`Antigravity` · `OpenCode` · `Claude Code` · `Codex` · `Cursor` · `Gemini CLI`)*

[![CI](https://github.com/hafizbasem/sovereign-winrust-setup/actions/workflows/ci.yml/badge.svg)](https://github.com/hafizbasem/sovereign-winrust-setup/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/hafizbasem/sovereign-winrust-setup?color=orange)](https://github.com/hafizbasem/sovereign-winrust-setup/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011%20x64-0078D4?logo=windows)](https://github.com/hafizbasem/sovereign-winrust-setup)
[![Pure Rust](https://img.shields.io/badge/Stack-100%25%20Pure%20Rust-B7410E?logo=rust)](https://github.com/hafizbasem/sovereign-winrust-setup)
[![Quick Start](https://img.shields.io/badge/Docs-Quick%20Start-16a34a)](docs/QUICK_START.md)

</div>

---

Turn any Windows 10/11 laptop or desktop into an ultra-fast, bloat-free, privacy-hardened, **WinRust-First 100% Pure-Rust powerhouse** — **without formatting**, **without losing Chrome/WhatsApp Web sessions**, and **without losing OneDrive-redirected Desktop/Documents files**.

Simply **clone or drop this repository into Antigravity, OpenCode, Claude Code, Codex, Cursor, or Gemini CLI** and tell your agent to run it — the agent automatically audits the machine, adapts to the exact hardware/OEM vendor (`Huawei`, `ASUS`, `Lenovo`, `Dell`, `HP`, `Desktop`), builds a 3-tier safety net, and executes every phase autonomously from start to finish.

---

## ✨ Architecture Overview

```mermaid
flowchart TD
    A["1. Forensic Hardware, OEM, Browser & OneDrive Audit (Audit_Report.md + JSON)"] --> B["2. Zero-Loss Safety Shield: Restore Points + Registry Exports + Browser/WhatsApp Backup"]
    B --> C["3. OneDrive File Rescue & Root Eradication (Zero File Loss + Permanent GPO Block)"]
    C --> D["4. OS Core Repair (DISM/SFC/WinSxS) + RemoveWindowsAI + Privacy/CDP/MMCSS/DoH DNS"]
    D --> E["5. Smart OEM Bloat Cutover (Huawei->HwCharge 8KB / ASUS->G-Helper / Lenovo->LLT)"]
    E --> F["6. WinRust-First Zero-Overlap Pure-Rust Stack: WinRust + Altair + Rustyard + Krokiet + Sniffnet + Rio"]
    F --> G["7. Privacy Chromium Browser (Helium w/ 100% Chrome Extensions & uBlock) + Oxid Liquid Glass, Dynamic Island & Desktop Fences"]
    G --> H["8. Auto High-Hz OLED Display + Native OLED Wallpaper + Final_Report.md + 3-Tier Emergency Rollback"]
```

---

## 🏆 WinRust-First, Zero-Overlap Architecture (Zero Duplicates!)

Every component built into **`HuhDept/WinRust`** has absolute priority. External Pure-Rust tools are installed **only** to fill gaps outside WinRust — **zero Electron, zero .NET desktop bloat, zero JVM, zero redundant tools**.

| Layer | Exclusive Owner | Verification / Details |
| :--- | :--- | :--- |
| **Desktop Shell, Taskbar, Explorer, Search, Task Manager, Disk Map, Photo Viewer, Settings, Notepad, Calc, Media Player** | **`HuhDept/WinRust`** *(all native modules)* | SHA-256 verified against `manifest.txt` • `~46 MB` total shell RAM • Plan B `fursonek/smooth` kept strictly as 3 MB standby in Backups |
| **Taskbar, Oxid Liquid Glass, Dynamic Island, Desktop Fences & High-Hz Display** | **`WinRust topbar`, `rtaskmgr`, `rust-explorer` & `07-Desktop-Visuals`** | **Tuned 42px `Oxid` Liquid Glass GPU Dock** (`glass.txt` floating pill + live seconds + 3-finger touchpad gestures + 14 styles via `-WinRustStyle`) + **Dynamic Island** (live clock & stats pill) + 20 taskbar options + Native **WinRust Speed Boost** (`Calm`, `autopurge`, reversible `Shell Blocker`) + **Auto High-Hz display upgrade** (60Hz -> 120Hz/144Hz/240Hz) + **Procedural Native OLED Liquid Glass Wallpaper** + **Dynamic Frosted-Glass Desktop Fences** + **Native Desktop Quick-Menus** (`desktop-menu.d`) + themed right-click menus (`desktop-menu-theme.txt`) + **Full `rust-explorer` upgrades** (`single-window` tabs, `auto-folder-sizes`, `zip-default-app`, `group-by-type-downloads`, `nav-icons`, `type-badges`, `zebra-rows`, `smooth-scroll`) + **6 verified mods** (`window-snap`, `media-widget`, `antigravity-status` + live plugin, `pomodoro`, `clipboard-history`, `resource-monitor`) + 12 themes |
| **Dual Complementary Pure-Rust App Stores** | **`Altair App Store`** *(Rust+GPUI)* + **`Rustyard`** *(Rust+Iced)* | Both SHA-256 verified • `Altair` manages all Windows apps (`WinGet`/`Store`/`Scoop`/`GitHub`) + clean uninstall quarantine & orphan cleanup • `Rustyard` adds `oxidize` discovery + MCP server |
| **Privacy Browser (100% Chrome Extensions)** | **`Helium Browser`** *(Chromium / Ungoogled)* | Zero Google/AI/Crypto bloat • built-in **uBlock Origin** fork • **100% Chrome Web Store Extensions** via privacy proxy • Optional Gecko alternative **`Zen Browser`** via `-IncludeZen` (auto `policies.json`) |
| **System & Network Utilities** | `Krokiet` • `Sniffnet` • `rustic` • `ouch` • `sendme` • `Espanso` • `PasteBar` | 100% Pure Rust / Rust+Tauri — Duplicate media cleaner, network monitor, encrypted backup, `.tar.zst/.xz` archive CLI, Iroh P2P transfer, text expander, clipboard collections |
| **Terminal, Shell & Dev CLI** | `Rio` (OLED) + `PowerShell 7` + `Starship` + `JetBrainsMono Nerd Font` + `Git` + `delta` + `eza` + `fd` + `ripgrep` + `bat` + `zoxide` + `Atuin` + `Yaak` + `xh` + `mise` + `uv` + `topgrade` + `CC-Switch` | Zero extra code editor installed by default (lean for AI IDE users on Antigravity/Cursor/OpenCode; opt-in to `Zed` via `-IncludeZed`) |
| **OEM Hardware Control (Auto-Detected)** | **Huawei -> `HwCharge`** • **ASUS -> `G-Helper`** • **Lenovo -> `LLT`** | Verifies live BIOS ACPI-WMI support (`75-80%` battery limit at `0 MB` RAM) before removing heavy vendor managers while preserving Fn/OSD & Audio services |

---

## 🤖 Option 1: Autonomous AI Agent Mode (Recommended — Zero Effort!)

Clone the repo and open it in **Antigravity**, **OpenCode**, **Claude Code**, **Codex**, **Cursor**, or **Gemini CLI**:

```powershell
git clone https://github.com/hafizbasem/sovereign-winrust-setup.git
```

Then send **ONE prompt**:

> `Read AGENTS.md, audit my machine first, and execute the full Sovereign-WinRust setup autonomously with maximum safety and privileges without losing any data.`

Native agent instruction files included:
- [`AGENTS.md`](AGENTS.md) — OpenCode, Antigravity, Codex, Cursor, Windsurf
- [`CLAUDE.md`](CLAUDE.md) — Claude Code
- [`GEMINI.md`](GEMINI.md) — Gemini CLI / Antigravity
- [`.github/copilot-instructions.md`](.github/copilot-instructions.md) — GitHub Copilot

---

## 💻 Option 2: Direct PowerShell Execution (For Humans)

Open **PowerShell as Administrator** inside the repository folder:

```powershell
# 1. Read-Only Forensic Audit (generates Audit_Report.md + machine-profile.json)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -AuditOnly

# 2. Full WinRust-First Pure-Rust Transformation (Default)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Full

# 3. Full + Isolated Browser Automation Pack (Playwright MCP + Patchright + Camoufox)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Full -IncludeAutomation

# 4. Gaming-Friendly Mode (preserves Xbox & GameBar services)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Gaming
```

### CLI Parameters Reference

| Flag | Values / Default | Purpose |
| :--- | :--- | :--- |
| `-Profile` | `Minimal` \| `Full` *(default)* \| `Gaming` | Controls package scope and Xbox/GameBar preservation |
| `-WinRustLang` | `en` *(default)* or any WinRust code | Sets WinRust UI language (`C:\ProgramData\WinRust\lang.txt`) |
| `-WinRustStyle` | `oxid` *(default)* \| `dock` \| `normal` \| `tiling` \| `win11-dark` \| etc. | Sets WinRust desktop/taskbar theme (`oxid` = Liquid Glass GPU Dock) |
| `-KeepRefreshRate` | Switch | Keeps current display Hz instead of upgrading to max native Hz (e.g. 120Hz/144Hz) |
| `-SkipWallpaper` | Switch | Keeps current wallpaper instead of generating the native OLED Liquid Glass wallpaper |
| `-SkipFences` | Switch | Skips automatic WinRust frosted-glass Desktop Fences grouping |
| `-AuditOnly` | Switch | Read-only forensic audit (`Audit_Report.md` + `machine-profile.json`) |
| `-IncludeAutomation` | Switch | Installs isolated `@playwright/mcp` + `Patchright` + `Camoufox` on `<Hub>\DevCache` |
| `-IncludeZen` | Switch | Also installs optional Gecko browser (`Zen Browser` with auto `policies.json`) |
| `-IncludeZed` | Switch | Opt-in installation of `Zed` Pure-Rust code editor |
| `-SkipDISM` | Switch | Skips `DISM /RestoreHealth` and `SFC /scannow` for faster re-runs |
| `-HubRoot` | Path *(auto-detected)* | Overrides automatic secondary-drive hub selection (e.g. `D:\SovereignHub`) |

---

## 🛟 3-Tier Emergency Rollback (100% Reversible Core)

Every destructive phase creates a Windows System Restore Point and exports original registry keys (`Winlogon`, `IFEO`, `Startup`) into `<Hub>\Backups\`.

```powershell
# Instant rollback (restores Explorer, WinRust, Windows Search, resets DNS & opens System Restore)
.\scripts\99-Emergency-Rollback.ps1 -ResetDNS -OpenSystemRestore
```

If you ever see a blank desktop after a Windows update: press **`Ctrl + Alt + Del` -> Task Manager -> Run new task -> `explorer.exe`**, then run `.\scripts\99-Emergency-Rollback.ps1`.

---

## 📁 Repository Structure

```text
sovereign-winrust-setup/
├── .github/
│   ├── workflows/ci.yml                 # Automated Windows AST + PSScriptAnalyzer + Live Audit CI
│   ├── ISSUE_TEMPLATE/                  # Structured Bug & Feature/OEM request forms
│   ├── PULL_REQUEST_TEMPLATE.md         # Contributor zero-overlap checklist
│   └── copilot-instructions.md          # GitHub Copilot instructions
├── AGENTS.md / CLAUDE.md / GEMINI.md    # Universal autonomous AI agent playbooks
├── Invoke-SovereignSetup.ps1            # Master one-command orchestrator (auto-unblocks ZIP MOTW)
├── PSScriptAnalyzerSettings.psd1        # PowerShell lint configuration
├── SECURITY.md / CONTRIBUTING.md / CHANGELOG.md / LICENSE
├── config/
│   ├── zen-policies.json                # Optional Zen Browser auto uBlock Origin + Bitwarden + DoH
│   ├── rio-config.toml                  # OLED pure-black GPU terminal config (PowerShell 7)
│   ├── starship.toml                    # Fast minimal Pure-Rust prompt
│   ├── topgrade.toml                    # Unified weekly updater config
│   └── espanso-starter.yml              # Starter Rust text-expansion snippets
├── docs/
│   └── QUICK_START.md                   # Step-by-step Quick Start & FAQ
└── scripts/
    ├── 00-Common.ps1                    # Dynamic interactive user/SID/drive/elevation library
    ├── 01-Audit-Machine.ps1             # Forensic audit -> Audit_Report.md + JSON profile
    ├── 02-Backup-And-Safety.ps1         # Restore Point 01 + Registry + Browser/WhatsApp backup
    ├── 03-Rescue-And-Eradicate-OneDrive.ps1 # Zero-loss OneDrive migration + root purge
    ├── 04-Core-Repair-Debloat-AI-Purge.ps1  # DISM/SFC + RemoveWindowsAI (PS 5.1) + OEM + DoH DNS
    ├── 05-Install-PureRust-Stack.ps1    # WinRust + Altair + Rustyard + Pure-Rust stack + Helium
    ├── 06-Configure-Shell-And-Verify.ps1 # Shell/Git/Taskbar/rust-explorer/Speed/Mods/Themes + Final_Report.md
    ├── 07-Desktop-Visuals-And-Display.ps1 # Auto High-Hz, Oxid Liquid Glass, OLED Wallpaper & Dynamic Fences
    └── 99-Emergency-Rollback.ps1        # Instant 3-tier recovery & rollback script
```

---

## ⚠️ Security & Trust Guarantees
See [`SECURITY.md`](SECURITY.md) for full details:
- **SHA-256 Verified Releases:** `WinRust`, `Altair App Store`, and `Rustyard` are all verified cryptographically against official release checksums; fake domain `winrust.com` is blocked in `hosts`.
- **OS Security Preserved:** Never disables Windows Defender, SmartScreen, UAC, or CPU mitigations.
- **Zero Unattended Data Deletion:** Existing browsers are backed up intact and never uninstalled automatically; `OneDrive` is only removed after verifying `0` remaining user files.

## License
MIT License — free to use, fork, share with friends, and improve.

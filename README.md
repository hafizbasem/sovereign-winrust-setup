<div align="center">

<img src="docs/assets/logo.svg" width="96" height="96" alt="Sovereign-WinRust Logo" />

# Sovereign-WinRust

**Zero-format, WinRust-first 100% Pure-Rust Windows 10/11 transformation & hardening suite — built for humans and autonomous AI coding agents.**

[![CI](https://github.com/hafizbasem/sovereign-winrust-setup/actions/workflows/ci.yml/badge.svg)](https://github.com/hafizbasem/sovereign-winrust-setup/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/hafizbasem/sovereign-winrust-setup?color=orange)](https://github.com/hafizbasem/sovereign-winrust-setup/releases)
[![Stars](https://img.shields.io/github/stars/hafizbasem/sovereign-winrust-setup?style=flat&color=eab308)](https://github.com/hafizbasem/sovereign-winrust-setup/stargazers)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Windows-10%20%7C%2011%20x64-0078D4?logo=windows)](https://github.com/hafizbasem/sovereign-winrust-setup)
[![Pure Rust](https://img.shields.io/badge/Stack-100%25%20Pure%20Rust-B7410E?logo=rust)](https://github.com/hafizbasem/sovereign-winrust-setup)
[![Live Site](https://img.shields.io/badge/Website-GitHub%20Pages-16a34a)](https://hafizbasem.github.io/sovereign-winrust-setup/)

<p>
  <a href="#-1-line-quick-start"><b>1-Line Quick Start</b></a> &bull;
  <a href="#-ai-agent-mode"><b>AI Agent Mode</b></a> &bull;
  <a href="#-measured-results"><b>Benchmarks</b></a> &bull;
  <a href="#-how-it-compares"><b>Compare</b></a> &bull;
  <a href="#-3-tier-emergency-rollback"><b>Rollback</b></a> &bull;
  <a href="docs/QUICK_START.md"><b>Docs</b></a>
</p>

<img src="docs/assets/hero-showcase.png" width="100%" alt="Sovereign-WinRust Oxid Liquid Glass Desktop, Dynamic Island, Desktop Fences & Verified Results" />

</div>

---

## ⚡ 1-Line Quick Start

Open **PowerShell as Administrator** and run one command:

```powershell
irm "https://raw.githubusercontent.com/hafizbasem/sovereign-winrust-setup/main/get.ps1" | iex
```

Or run a **Read-Only Forensic Audit** first (makes zero changes, outputs `Audit_Report.md` + `machine-profile.json`):

```powershell
$env:SOVEREIGN_ARGS = '-AuditOnly'; irm "https://raw.githubusercontent.com/hafizbasem/sovereign-winrust-setup/main/get.ps1" | iex
```

> [!CAUTION]
> **Always inspect remote scripts before executing them.** Run `irm "https://raw.githubusercontent.com/hafizbasem/sovereign-winrust-setup/main/get.ps1" | Out-Host` to read every line first, or clone the repo manually below.

---

## 🤖 AI Agent Mode (Zero Effort — Fully Autonomous!)

Drop this repository into **Antigravity**, **OpenCode**, **Claude Code**, **Codex**, **Cursor**, **Windsurf**, or **Gemini CLI**:

```powershell
git clone https://github.com/hafizbasem/sovereign-winrust-setup.git
```

Send **ONE prompt**:

> `Read AGENTS.md, audit my machine first, and execute the full Sovereign-WinRust setup autonomously with maximum safety and zero data loss.`

Native agent instructions included for every major coding agent: [`AGENTS.md`](AGENTS.md) · [`CLAUDE.md`](CLAUDE.md) · [`GEMINI.md`](GEMINI.md) · [`.github/copilot-instructions.md`](.github/copilot-instructions.md).

---

## 📊 Measured Results (Real Hardware — Zero Format)

Measured on a **16 GB RAM HUAWEI MateBook 14 OLED (`Intel Core Ultra 5 125H`, `Windows 11 26H2`)** with **zero files lost** and **zero Chrome/WhatsApp Web sessions broken**:

| Metric | Stock Windows 11 | After Sovereign-WinRust | Impact |
| :--- | :---: | :---: | :---: |
| **Legacy Shell Bloat (`explorer` / `SearchHost` / `StartMenu` / `WebView2`)** | `1,403 MB` | **`0 MB` legacy processes** | **-1.4 GB RAM saved** |
| **OEM Bloat (`Huawei PC Manager` -> `HwCharge` 8 KB BIOS task)** | `514 MB` RAM / `1.62 GB` | **`0 MB` RAM** (`80%` BIOS limit intact) | **-514 MB RAM / -1.62 GB** |
| **`C:` Drive Free Space** | `81.20 GB` | **`93.28 GB`** | **+12.08 GB reclaimed** |
| **OLED Display Refresh Rate** | `2880x1920 @ 60 Hz` | **`2880x1920 @ 120 Hz`** | **2x smoother UI** |
| **OneDrive / Copilot / Recall / CoreAI / CrossDevice** | Active (`131K+` redirected files) | **`0` packages remaining** (`100%` rescued) | **Zero file loss** |
| **DNS & OS Security** | Plaintext Router DNS | **Encrypted AdGuard DoH** • Defender/UAC/NPU **ON** | **Hardened, not gutted** |

---

## ⚔️ How It Compares

| Capability | **Sovereign-WinRust** | Chris Titus WinUtil | Win11Debloat | AtlasOS / ReviOS |
| :--- | :---: | :---: | :---: | :---: |
| **Zero-Format (Safe on Live Daily PC)** | ✅ Yes | ✅ Yes | ✅ Yes | ⚠️ Clean ISO recommended |
| **WinRust-First 100% Pure-Rust Ecosystem** | ✅ Native (`Oxid` + `Fences` + `Dynamic Island`) | ❌ Stock Explorer | ❌ Stock Explorer | ❌ Stock Explorer |
| **Autonomous AI Agent Playbook (`AGENTS.md`)** | ✅ Native (6+ AI agents) | ❌ Manual GUI | ❌ Manual CLI | ❌ Manual Playbook |
| **Zero-Loss OneDrive File Rescue Gate (`0`-file check)** | ✅ Automatic | ❌ No | ⚠️ Removes only | ⚠️ Removes only |
| **Zero-Loss Browser / WhatsApp Web Backup** | ✅ Automatic | ❌ No | ❌ No | ❌ No |
| **Auto OEM Cutover (Huawei / ASUS / Lenovo)** | ✅ BIOS-verified | ❌ No | ❌ No | ❌ No |
| **Keeps Defender, UAC, SmartScreen & NPU Intact** | ✅ Always | ✅ Optional | ✅ Yes | ⚠️ Optional weakening |
| **3-Tier Instant Rollback (`99-Emergency-Rollback.ps1`)** | ✅ 1 Command | ⚠️ Partial | ⚠️ Partial | ❌ Reinstall |

---

## 🏗️ Architecture Pipeline

```mermaid
flowchart TD
    A["1. Forensic Hardware, OEM, Browser & OneDrive Audit (Audit_Report.md + JSON)"] --> B["2. Zero-Loss Safety Shield: Restore Points + Registry Exports + Browser/WhatsApp Backup"]
    B --> C["3. OneDrive File Rescue & Root Eradication (Zero File Loss + Permanent GPO Block)"]
    C --> D["4. OS Core Repair (DISM/SFC/WinSxS) + RemoveWindowsAI + Native Sudo + MMCSS + AdGuard DoH"]
    D --> E["5. Smart OEM Bloat Cutover (Huawei->HwCharge 8KB / ASUS->G-Helper / Lenovo->LLT)"]
    E --> F["6. WinRust-First Zero-Overlap Pure-Rust Stack: WinRust + Altair + Rustyard + Krokiet + Sniffnet + Rio"]
    F --> G["7. Helium Browser (100% Chrome Extensions) + Oxid Liquid Glass + Dynamic Island + Desktop Fences"]
    G --> H["8. Auto High-Hz Display + Native OLED Wallpaper + Final_Report.md + 3-Tier Emergency Rollback"]
```

---

## 🏆 WinRust-First, Zero-Overlap Stack (Zero Duplicates!)

Every built-in module of **`HuhDept/WinRust`** has absolute priority. External Pure-Rust tools are installed **only** to fill gaps outside WinRust — **zero Electron, zero .NET desktop bloat, zero JVM, zero redundant tools**.

| Layer | Exclusive Owner | Details & Verification |
| :--- | :--- | :--- |
| **Shell, Taskbar, Explorer, Search, Task Manager, Disk Map, Photo Viewer, Settings, Notepad, Calc, Media Player** | **`HuhDept/WinRust`** *(all native modules)* | SHA-256 verified against `manifest.txt` • Plan B `fursonek/smooth` saved strictly as 3 MB standby in Backups |
| **Oxid Liquid Glass, Dynamic Island, Desktop Fences, Speed Boost & High-Hz** | **`WinRust` + `07-Desktop-Visuals`** | **42px `Oxid` Liquid Glass Dock** (`glass.txt` + 14 styles via `-WinRustStyle`) + **Dynamic Island** + **3-finger touchpad gestures** + **WinRust Speed** (`Calm`, `autopurge`, reversible `Shell Blocker`) + **Auto High-Hz** (`120Hz/144Hz/240Hz`) + **Native OLED Wallpaper** + **Dynamic Desktop Fences** + **Desktop Quick-Menus** (`desktop-menu.d`) + themed right-click menus + **`rust-explorer` power-ups** (`single-window`, `auto-folder-sizes`, `zip-default-app`, `group-by-type-downloads`) + **6 verified mods** + live Antigravity status plugin + 12 themes |
| **Dual Complementary Pure-Rust App Stores** | **`Altair App Store`** *(Rust+GPUI)* + **`Rustyard`** *(Rust+Iced)* | Both SHA-256 verified • `Altair` manages all Windows apps (`WinGet`/`Store`/`Scoop`/`GitHub`) + orphan cleaner • `Rustyard` adds `oxidize` discovery + MCP server |
| **Privacy Browser (100% Chrome Extensions)** | **`Helium Browser`** *(Ungoogled Chromium)* | Zero Google/AI/Crypto bloat • built-in **uBlock Origin** • **100% Chrome Web Store Extensions** • Optional **`Zen Browser`** via `-IncludeZen` |
| **System & Network Utilities** | `Krokiet` • `Sniffnet` • `rustic` • `ouch` • `sendme` • `Espanso` • `PasteBar` | 100% Pure Rust / Rust+Tauri — Duplicate media cleaner, network monitor, encrypted backup, `.tar.zst/.xz` CLI, Iroh P2P transfer, text expander, clipboard collections |
| **Terminal, Shell & Dev CLI** | `Rio` (OLED) + `PowerShell 7` + `Starship` + `JetBrainsMono Nerd Font` + `Git` + `delta` + `gitui` + `tealdeer` (`tldr`) + `dua-cli` + `Trippy` + `eza` + `fd` + `ripgrep` + `bat` + `zoxide` + `Atuin` + `Yaak` + `xh` + `mise` + `uv` + `topgrade` + `CC-Switch` | Zero extra code editor by default (opt-in `Zed` via `-IncludeZed`) • Optional Pure-Rust fuzzy finder `skim` via `-UseSkim` • Auto-primed offline `tldr` cache |
| **Day-2 Maintenance & Zero-Remnant Hygiene** | **`scripts/08-Maintenance-And-Hygiene.ps1`** | Prunes dead/stale WinGet PATH entries, deduplicates Per-User vs System toolchains (e.g. duplicate `Google Cloud SDK` saving ~650+ MB), root-purges orphaned apps (`-PurgeApps`), and updates WinGet/npm/`gcloud`/`tldr` with strict SHA-256 verification |
| **Pure-Rust Office & PDF Suite (`-IncludeOffice`)** | **`ArtCraft` (`WordCraft` · `PdfCraft` · `GridCraft` · `DeckCraft`)** | Optional 100% Pure-Rust `.docx` / `.pdf` / `.xlsx` / `.pptx` suite via WinGet + automatic clean `HKCU` file associations (plus `PhotoView`, `WinRust Notepad` & `rust-explorer` ZIP handlers) |
| **Blood Formal Policy, Agent Skill & Headless Browser (`-IncludeBlood`, `-IncludeBloodBrowser`)** | **`anomalyco/blood` (`v0.0.30+`)** + **`blood/sovereign-policy/`** + **`blood-browser`** | SHA-256 verified Blood compiler (`<Hub>\DevCache\blood`), auto-synced official Blood `SKILL.md` (`~/.agents/skills/blood`), pure `caps: []` `@sealed` formal safety verifier, and optional 26-38 MB single-file Chromium-free `blood-browser` (Markdown/screenshots/Playwright/MCP) |
| **OEM Hardware Control (Auto-Detected)** | **Huawei -> `HwCharge`** • **ASUS -> `G-Helper`** • **Lenovo -> `LLT`** | Verifies live BIOS ACPI-WMI support (`75-80%` battery limit at `0 MB` RAM) before removing vendor bloat while preserving Fn/OSD & Audio |

---

## 💻 Manual Execution & CLI Parameters

```powershell
git clone https://github.com/hafizbasem/sovereign-winrust-setup.git
cd sovereign-winrust-setup

# 1. Read-Only Forensic Audit
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -AuditOnly

# 2. Full Transformation (Default)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Full

# 3. Full + Isolated Browser Automation Pack (Playwright MCP + Patchright + Camoufox on DevCache)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Full -IncludeAutomation

# 4. Gaming-Friendly Mode (preserves Xbox & GameBar services)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Gaming

# 5. Day-2 Maintenance (PATH Hygiene + Duplicate Toolchain Cleanup + Unified Updater)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -MaintenanceOnly

# 6. Targeted Root Purge for Stubborn Orphaned Apps (with DryRun preview)
powershell -ExecutionPolicy Bypass -File .\scripts\08-Maintenance-And-Hygiene.ps1 -PurgeApps @('CapCut') -CleanPath -DryRun
```

| Flag | Values / Default | Purpose |
| :--- | :--- | :--- |
| `-Profile` | `Minimal` \| `Full` *(default)* \| `Gaming` | Controls package scope and Xbox/GameBar preservation |
| `-WinRustStyle` | `oxid` *(default)* \| `caelestia` \| `dock` \| `normal` \| `tiling` \| etc. | Sets WinRust desktop/taskbar theme (15 styles incl. WinRust v0.9.1 `caelestia`) |
| `-WinRustLang` | `en` *(default)* or any WinRust language code | Sets WinRust UI language (`C:\ProgramData\WinRust\lang.txt`) |
| `-AuditOnly` | Switch | Read-only forensic audit (`Audit_Report.md` + `machine-profile.json`, incl. WinRust & Blood versions) |
| `-MaintenanceOnly` | Switch | Runs Phase 7 Day-2 maintenance: PATH hygiene, toolchain deduplication, Blood & unified updater, and crash-dump cleanup |
| `-IncludeAutomation` | Switch | Installs isolated `@playwright/mcp` + `Patchright` + `Camoufox` on `<Hub>\DevCache` |
| `-IncludeBlood` | Switch | Installs SHA-256 verified `anomalyco/blood` (`v0.0.30+`) onto `<Hub>\DevCache\blood` + PATH + `BLOOD_HOME` + official `.agents/skills/blood` |
| `-IncludeBloodBrowser` | Switch | Installs SHA-256 verified `context-dot-dev/blood-browser` (Chromium-free single-file Blood headless browser + MCP server) into `Tools\RustBin` |
| `-IncludeOffice` | Switch | Installs 100% Pure-Rust `ArtCraft` Office & PDF suite (`WordCraft`, `PdfCraft`, `GridCraft`, `DeckCraft`) + clean file associations |
| `-IncludeZen` | Switch | Also installs optional Gecko browser (`Zen Browser` with auto `policies.json`) |
| `-IncludeZed` | Switch | Opt-in installation of `Zed` Pure-Rust code editor |
| `-UseSkim` | Switch | Opt-in installation of Pure-Rust `skim` (`sk.exe`) fuzzy finder instead of Go `fzf` |
| `-KeepRefreshRate` | Switch | Keeps current monitor Hz instead of upgrading to max native Hz |
| `-SkipWallpaper` | Switch | Keeps existing wallpaper instead of generating the OLED Liquid Glass wallpaper |
| `-SkipFences` | Switch | Skips automatic WinRust frosted-glass Desktop Fences grouping |
| `-SkipDISM` | Switch | Skips `DISM /RestoreHealth` and `SFC /scannow` for faster re-runs |
| `-HubRoot` | Path *(auto-detected)* | Overrides automatic secondary-drive hub selection (e.g. `D:\SovereignHub`) |

---

## 🛟 3-Tier Emergency Rollback

Every destructive phase creates a Windows System Restore Point and exports original registry keys (`Winlogon`, `IFEO`, `Startup`) into `<Hub>\Backups\`.

```powershell
.\scripts\99-Emergency-Rollback.ps1 -ResetDNS -OpenSystemRestore
```

If you ever see a blank desktop after a Windows update: press **`Ctrl + Alt + Del` -> Task Manager -> Run new task -> `explorer.exe`**, then run `.\scripts\99-Emergency-Rollback.ps1`.

---

## ❓ Frequently Asked Questions

<details>
<summary><b>Will this delete my Chrome tabs, WhatsApp Web sessions, or OneDrive Desktop files?</b></summary>
<br>
No. Phase 1 backs up every detected browser profile (preserving IndexedDB / WhatsApp Web / cookies / extensions) and <b>never</b> uninstalls your existing browser. Phase 2 migrates all OneDrive Known Folders to local storage and enforces a strict <code>0</code>-file safety gate before removing OneDrive.
</details>

<details>
<summary><b>Does it disable Windows Defender, SmartScreen, or Windows Update security patches?</b></summary>
<br>
No. Windows Defender real-time protection, SmartScreen, UAC, NPU drivers, and monthly Windows Security Updates remain fully active. Only targeted exclusions for verified WinRust, DevCache, and Tools directories are added.
</details>

<details>
<summary><b>Can I run this on a laptop with only a C: drive (no D: drive)?</b></summary>
<br>
Yes. <code>scripts/00-Common.ps1</code> dynamically selects the largest secondary NTFS drive with at least 20 GB free, and automatically falls back to <code>C:\SovereignHub</code> on single-drive machines.
</details>

<details>
<summary><b>How do I switch back to stock Windows Explorer or undo WinRust?</b></summary>
<br>
Run <code>.\scripts\99-Emergency-Rollback.ps1 -ResetDNS -OpenSystemRestore</code> as Administrator. It rolls back WinRust, restores <code>explorer.exe</code>, removes the WinRust Shell Blocker IFEO keys, re-enables Windows Search, resets DNS, and opens System Restore.
</details>

---

## 📁 Repository Structure

```text
sovereign-winrust-setup/
├── get.ps1                              # Auditable 1-line remote bootstrapper (irm | iex)
├── Invoke-SovereignSetup.ps1            # Master one-command orchestrator (auto-unblocks ZIP MOTW)
├── AGENTS.md / CLAUDE.md / GEMINI.md    # Autonomous AI agent playbooks
├── PSScriptAnalyzerSettings.psd1        # PowerShell lint configuration
├── SECURITY.md / CONTRIBUTING.md / CODE_OF_CONDUCT.md / CHANGELOG.md / LICENSE
├── .github/
│   ├── workflows/ci.yml                 # Automated Windows AST + PSScriptAnalyzer + Live Audit CI
│   ├── workflows/release.yml            # Automated ZIP + SHA256SUMS release packager
│   ├── dependabot.yml                   # Weekly GitHub Actions dependency updates
│   ├── ISSUE_TEMPLATE/                  # Structured Bug & Feature/OEM forms
│   └── PULL_REQUEST_TEMPLATE.md         # Zero-overlap PR checklist
├── config/                              # Rio OLED, Starship, Topgrade, Espanso, Zen policies
├── blood/sovereign-policy/              # Blood v0.0.30 (caps: []) formal policy & safety-gate verifier
├── docs/
│   ├── index.html                       # Live GitHub Pages landing site
│   ├── QUICK_START.md                   # Step-by-step guide
│   ├── LAUNCH_KIT.md                    # Reddit / HN / Discord launch kit
│   └── assets/                          # logo.svg, hero-showcase.png, social-preview.png
└── scripts/                             # Modular Phase 0–7 (incl. 08-Maintenance-And-Hygiene) + 99-Emergency-Rollback.ps1
```

---

## ⭐ Star History

<a href="https://star-history.com/#hafizbasem/sovereign-winrust-setup&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=hafizbasem/sovereign-winrust-setup&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=hafizbasem/sovereign-winrust-setup&type=Date" />
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=hafizbasem/sovereign-winrust-setup&type=Date" width="100%" />
 </picture>
</a>

---

## License & Security
Distributed under the **MIT License** ([LICENSE](LICENSE)). See [SECURITY.md](SECURITY.md) for SHA-256 supply-chain verification details and [CONTRIBUTING.md](CONTRIBUTING.md) to add OEM profiles or verified Rust tools.

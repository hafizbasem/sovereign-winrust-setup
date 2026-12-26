# Sovereign-WinRust 🦀⚡

> **Autonomous, Zero-Format, 100% Pure-Rust Windows 11 Transformation & Hardening Suite — Built for Humans and AI Coding Agents.**

Turn any Windows 11 laptop or desktop into an ultra-fast, bloat-free, privacy-hardened, **100% Pure-Rust powerhouse** — **without formatting**, **without losing Chrome/WhatsApp Web sessions**, and **without losing OneDrive-redirected Desktop/Documents files**.

Simply **drop this repository into Antigravity, OpenCode, Claude Code, Codex, Cursor, or Gemini CLI** and tell your agent to run it — the agent will automatically audit the machine in **Arabic**, adapt to the exact hardware/OEM vendor (Huawei, ASUS, Lenovo, Dell, HP, Desktop), build a safety net, and execute every phase autonomously from start to finish.

---

## ✨ What This Repository Does (End-to-End)

```mermaid
flowchart TD
    A["1. Forensic Hardware, OEM, Browser & OneDrive Audit (Arabic Report + JSON)"] --> B["2. Zero-Loss Safety Shield: Restore Points + Registry Exports + Browser/WhatsApp Backup"]
    B --> C["3. OneDrive File Rescue & Root Eradication (Zero File Loss + Permanent GPO Block)"]
    C --> D["4. OS Core Repair (DISM/SFC/WinSxS) + RemoveWindowsAI + Privacy/CDP/MMCSS/DoH DNS"]
    D --> E["5. Smart OEM Bloat Cutover (Huawei->HwCharge 8KB / ASUS->G-Helper / Lenovo->LLT)"]
    E --> F["6. WinRust-First Zero-Overlap Pure-Rust Stack: WinRust + Altair + Rustyard + Krokiet + Sniffnet + Rio"]
    F --> G["7. Privacy Browser (Zen auto-configured w/ uBlock + Bitwarden + Native PDF) + Optional Automation"]
    G --> H["8. Before vs After Verification Report (Arabic) + 3-Tier Emergency Rollback"]
```

### 🏆 Key Highlights
- **Zero-Format & Zero-Data-Loss:** Automatically detects and backs up all browser profiles (Chrome, Edge, Brave, Firefox — including WhatsApp Web IndexedDB) and safely migrates OneDrive-redirected `Desktop`/`Documents`/`Pictures` back to local storage *before* eradicating OneDrive.
- **Hardware & OEM Aware:** Dynamically detects your CPU (`Intel Core Ultra`, `AMD Ryzen`), GPU (`Intel Arc`, `NVIDIA`, `AMD`), drives (auto-routes backups & `DevCache` to secondary NTFS drive like `D:` if available, or `C:\SovereignHub`), and laptop vendor:
  - **Huawei MateBook:** Verifies BIOS ACPI-WMI support with `HwChargeCli` (`8 KB`, `0 MB` RAM) for 75%–80% battery limit before removing bloated `Huawei PC Manager` while preserving `HW OSD` (Fn keys).
  - **ASUS:** Downloads `G-Helper` as a zero-bloat replacement for Armoury Crate.
  - **Lenovo:** Downloads `Lenovo Legion Toolkit` as a replacement for Vantage.
- **WinRust-First, Zero-Overlap 100% Pure-Rust Stack (WinRust Owns All Built-in Shell/Desktop Modules — Zero Duplicates, Zero Electron/.NET/JVM Bloat):**
  - **All-in-One Desktop Core (`WinRust` Absolute Priority):** `WinRust` natively owns Taskbar (`topbar`), Shell & File Explorer (`rust-explorer` + built-in ZIP/7z), Instant NTFS Search (`rust-search`), Task Manager + `rs-du` (`rtaskmgr-win32`), Disk Usage Map (`wiztree` / `WinRust Disk`), Photo Viewer (`photoview`), Settings (`rust-settings` with Arabic/English UI switch `-WinRustLang en|ar`), Shortcuts (`rust-shortcuts`), and `wintools` (Notepad, Calculator, Media Player, Regedit, Event Viewer, Device Manager, Disk Management). Auto-configures **11 topbar telemetry & productivity widgets** (compact CPU/RAM pill, GPU, live Network speed, Calendar live seconds clock, `PrtSc` region snip + auto-copy, translucent glass previews, Recycle Bin button), guarantees **bilingual keyboard switching (`Win+Space`, `Alt+Shift`, `Ctrl+Shift`, and clickable `ENG/ARA` taskbar switcher)**, installs **3 official verified mods** (`window-snap`, `media-widget`, `antigravity-status`), and deploys **12 official WinRust themes** (`Mist Teal` + `Resource Colors`) *(with `fursonek/smooth` saved strictly as a 3 MB emergency standby file in Backups)*.
  - **Dual Complementary Pure-Rust App Stores:** **`Altair App Store`** (`Pure Rust + GPUI` — all Windows apps across WinGet/MS Store/Scoop/GitHub + Clean Uninstall Quarantine & Orphan Cleanup) + **`Rustyard`** (`Pure Rust + Iced` — Rust alternatives discovery via `oxidize` + built-in MCP Server for AI agents).
  - **System, Media & Utilities (Zero Overlap with WinRust):** `Krokiet` (`Czkawka` Rust+Slint duplicate/similar media cleaner), `Sniffnet` (Rust Network Monitor), `rustic` (Rust encrypted backup), `ouch` (Rust `.tar.zst`/`.xz` archive CLI), `sendme` (Rust Iroh P2P transfer), `Espanso` (Text Expander), `PasteBar` (Clipboard Manager).
  - **Dev, API & AI Agent Stack:** `Rio` (OLED GPU terminal + `JetBrainsMono Nerd Font`) + `Starship` on `PowerShell 7`, `eza`, `fd`, `ripgrep`, `bat`, `zoxide`, `Atuin`, `delta` (auto-wired into `.gitconfig`), `Yaak` (GUI API client), `xh` (HTTP CLI), `mise`, `uv`, `topgrade`, `CC-Switch` *(no extra code editor installed by default so AI IDE users on Antigravity/Cursor/OpenCode stay lean; opt-in to `Zed` via `-IncludeZed`)*.
- **Deep AI & Telemetry Eradication:** Runs `zoicware/RemoveWindowsAI` (preserving Windows Defender & NPU), disables `CDP`/`CrossDeviceResume`/`WSearch`/`EdgeUpdate`, blocks fake `winrust.com` in `hosts`, sets encrypted **AdGuard DoH DNS**, enables **Developer Mode**, **LongPaths**, **HAGS**, **Balanced Power Plan**, and safe **MMCSS** latency tuning (`SystemResponsiveness = 0`, `GPU Priority = 8`) without compromising OS security.
- **Browser & Automation Excellence:** Installs `Zen Browser` with enterprise `policies.json` (auto-installing `uBlock Origin` + `Bitwarden` + AdGuard DoH + Zero Telemetry + native PDF reader), optional `-IncludeChromium` for `Helium Browser`, and optional `-IncludeAutomation` for isolated `Playwright MCP` + `Patchright` + `Camoufox` stored off `C:`.

---

## 🤖 Option 1: Autonomous AI Agent Mode (Recommended — Zero Effort!)

Drop this repository into **Antigravity**, **OpenCode**, **Claude Code**, **Codex**, **Cursor**, or **Gemini CLI**, and send ONE prompt (in Arabic or English):

> **Arabic prompt:** `ادرس جهازي بالكامل بالعربي ونفّذ خطة Sovereign-WinRust كاملة بأعلى الصلاحيات خطوة بخطوة بدون ما تضيع أي بيانات.`
>
> **English prompt:** `Audit my machine in Arabic and run the full Sovereign-WinRust setup autonomously with maximum safety and privileges.`

This repo includes native instruction files for every major AI agent:
- `AGENTS.md` (OpenCode, Antigravity, Codex, Cursor, Windsurf)
- `CLAUDE.md` (Claude Code)
- `GEMINI.md` (Gemini CLI / Antigravity)
- `.github/copilot-instructions.md` (GitHub Copilot / VS Code)

---

## 💻 Option 2: Direct PowerShell Execution (For Humans)

Open **PowerShell as Administrator** inside the repository folder:

```powershell
# 1. Audit your machine first (Read-Only — generates Arabic report + machine-profile.json)
.\Invoke-SovereignSetup.ps1 -AuditOnly

# 2. Run the Full Pure-Rust Sovereign Transformation (Standard + Pure-Rust + Browsers)
.\Invoke-SovereignSetup.ps1 -Profile Full

# 3. Run Full + Developer Browser Automation Pack (optional: -IncludeChromium for Helium, -IncludeZed for Zed)
.\Invoke-SovereignSetup.ps1 -Profile Full -IncludeAutomation

# 4. Gaming-Friendly Mode (preserves Xbox/GameBar services while optimizing everything else)
.\Invoke-SovereignSetup.ps1 -Profile Gaming
```

### Profiles Available
| Profile | What It Installs & Configures |
| :--- | :--- |
| `Minimal` | Safety Backups + OneDrive Rescue/Eradication + OS Repair + AI/Telemetry Purge + `WinRust` + `Zen Browser` |
| `Full` *(Default)* | Everything in `Minimal` + Zero-Overlap 100% Pure-Rust Stack (`Altair App Store`, `Rustyard`, `Krokiet`, `Sniffnet`, `rustic`, `ouch`, `sendme`, `Rio`, `Starship`, `eza`, `fd`, `ripgrep`, `bat`, `zoxide`, `Atuin`, `mise`, `delta`, `Yaak`, `xh`, `uv`, `topgrade`, `Espanso`, `PasteBar`, `CC-Switch`) |
| `Gaming` | Everything in `Full` while keeping Xbox/GameBar services intact for Game Pass / multiplayer games |

---

## 🛟 3-Tier Emergency Rollback (100% Reversible Core)

Every destructive step creates a Windows System Restore Point and exports original registry keys (`Winlogon`, `IFEO`, `Startup`) into your backup hub.

```powershell
# One-command emergency rollback (restores Explorer, WinRust, and opens System Restore)
.\scripts\99-Emergency-Rollback.ps1
```

If you ever see a blank desktop after a Windows update: press **`Ctrl + Alt + Del` → Task Manager → Run new task → `explorer.exe`**, then run `.\scripts\99-Emergency-Rollback.ps1`.

---

## 📁 Repository Structure

```text
sovereign-winrust-setup/
├── AGENTS.md                           # Universal autonomous agent playbook (Arabic output)
├── CLAUDE.md                           # Claude Code autonomous instructions
├── GEMINI.md                           # Gemini CLI / Antigravity instructions
├── .github/copilot-instructions.md     # GitHub Copilot instructions
├── README.md                           # Project overview (English)
├── LICENSE                             # MIT License
├── Invoke-SovereignSetup.ps1           # Master one-command orchestrator
├── config/
│   ├── zen-policies.json               # Zen Browser auto uBlock Origin + Bitwarden + DoH
│   ├── starship.toml                   # Minimal fast Rust shell prompt
│   ├── rio-config.toml                 # OLED pure-black GPU terminal config
│   ├── topgrade.toml                   # Unified weekly updater config
│   └── espanso-starter.yml             # Starter Rust text-expansion snippets
├── docs/
│   └── ARABIC_GUIDE.md                 # Complete Arabic user guide & FAQ
└── scripts/
    ├── 00-Common.ps1                   # Dynamic user/drive/elevation helper library
    ├── 01-Audit-Machine.ps1            # Forensic audit -> Arabic report + JSON profile
    ├── 02-Backup-And-Safety.ps1        # Restore Point + Registry + Browser/WhatsApp backup
    ├── 03-Rescue-And-Eradicate-OneDrive.ps1 # Zero-loss OneDrive migration + root purge
    ├── 04-Core-Repair-Debloat-AI-Purge.ps1  # DISM/SFC + RemoveWindowsAI + OEM + MMCSS + DoH
    ├── 05-Install-PureRust-Stack.ps1   # WinRust + 100% Pure-Rust apps + Zen/Helium + Automation
    ├── 06-Configure-Shell-And-Verify.ps1    # Shell/Git/Espanso wiring + Before/After Arabic report
    └── 99-Emergency-Rollback.ps1       # Instant 3-tier recovery & rollback script
```

---

## ⚠️ Security & Trust Notes
- **Official Sources Only:** `WinRust` is downloaded strictly from `github.com/HuhDept/WinRust/releases` with SHA-256 verification against `manifest.txt`. The fake lookalike domain `winrust.com` is automatically blocked in `C:\Windows\System32\drivers\etc\hosts`.
- **Security Preserved:** This suite **never** disables Windows Defender, SmartScreen, UAC, or CPU security mitigations.
- **No Unattended Data Deletion:** Existing browsers (like Google Chrome) are **never** uninstalled automatically; they are backed up intact and kept alongside `Zen Browser` until the user manually confirms full migration.

## License
MIT License — free to use, fork, share with friends, and improve.

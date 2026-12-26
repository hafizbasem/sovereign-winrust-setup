# Quick Start Guide — Sovereign-WinRust 🦀⚡

This guide walks you through transforming any **Windows 10 / 11** laptop or desktop into a blazing-fast, zero-bloat, **WinRust-First 100% Pure-Rust workstation** — **without formatting**, **without losing files**, and **without losing browser or WhatsApp Web sessions**.

---

## Option 1: Zero-Effort Autonomous AI Agent Mode (Recommended)

1. Clone or download this repository:
   ```powershell
   git clone https://github.com/hafizbasem/sovereign-winrust-setup.git
   ```
2. Open the folder in any AI coding agent (**Antigravity**, **OpenCode**, **Claude Code**, **Codex**, **Cursor**, **Windsurf**, or **Gemini CLI**).
3. Send one prompt:
   > **`Read AGENTS.md, audit my machine first, and execute the full Sovereign-WinRust setup autonomously with maximum safety and privileges without losing any data.`**
4. Sit back — the agent automatically reads `AGENTS.md`, audits your hardware/OEM/OneDrive/browsers, builds a 3-tier safety backup, and executes every phase cleanly.

---

## Option 2: Direct PowerShell Mode (Administrator)

Open **PowerShell as Administrator** inside the repository folder:

```powershell
# 1. Read-Only Forensic Audit (no changes made; outputs Audit_Report.md + machine-profile.json)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -AuditOnly

# 2. Full Transformation (WinRust + Full rust-explorer + Taskbar Widgets + Altair & Rustyard + Helium)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Full

# 3. Full + Isolated Developer Browser Automation Pack (Playwright MCP + Patchright + Camoufox)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Full -IncludeAutomation

# 4. Gaming-Friendly Mode (keeps Xbox & GameBar services intact)
powershell -ExecutionPolicy Bypass -File .\Invoke-SovereignSetup.ps1 -Profile Gaming
```

### Useful Optional Flags
- `-WinRustStyle <style>` — Sets WinRust theme (`oxid` Liquid Glass by default; also supports `dock`, `normal`, `tiling`, `win11-dark`, `ruby`, `lagoon`, etc.).
- `-WinRustLang <code>` — Sets WinRust interface language (default `en`; supports `en`, `de`, `es`, `fr`, `ja`, `ko`, `pt`, `ru`, `tr`, `uk`, `zh`, `ar`, etc.).
- `-KeepRefreshRate` — Keeps current monitor Hz instead of upgrading to max native Hz (e.g., 120Hz/144Hz).
- `-SkipWallpaper` — Keeps your existing wallpaper instead of generating the native OLED Liquid Glass wallpaper.
- `-SkipFences` — Skips automatic WinRust frosted-glass Desktop Fences grouping.
- `-IncludeZen` — Also installs `Zen Browser` with enterprise `policies.json` (`uBlock Origin` + `Bitwarden` + AdGuard DoH).
- `-IncludeZed` — Opt-in installation of the `Zed` Pure-Rust code editor.
- `-SkipDISM` — Skips `DISM` and `SFC` health scans on faster re-runs.

---

## 30-Second Safety & Rollback Guarantees
- **Your existing browser (Chrome/Edge/Firefox) is NEVER deleted:** All profiles (including WhatsApp Web IndexedDB) are backed up to `<Hub>\Backups\` and kept intact alongside **Helium Browser**.
- **Your OneDrive files are NEVER lost:** All `Desktop`, `Documents`, `Pictures`, `Music`, and `Videos` files are safely migrated to local storage first; the `OneDrive` folder is only deleted after verifying **0** real user files remain.
- **Windows Security stays ON:** Windows Defender, SmartScreen, UAC, and CPU mitigations remain fully active.
- **Instant Rollback:** Run `.\scripts\99-Emergency-Rollback.ps1 -ResetDNS -OpenSystemRestore` as Administrator at any time (or press `Ctrl+Alt+Del` -> Task Manager -> `explorer.exe`).

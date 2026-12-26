# Claude Code Instructions — Sovereign-WinRust

Read and strictly follow **`AGENTS.md`** in this repository root.

Key reminders for Claude Code:
1. **Communicate with the user in clear, concise English** across audits, plans, progress updates, and final verification reports.
2. Start EVERY run with the read-only forensic audit: `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\01-Audit-Machine.ps1`.
3. Present the diagnostic summary (`Audit_Report.md`) clearly, then run `.\Invoke-SovereignSetup.ps1` (elevated via `gsudo`) end-to-end when authorized.
4. Never disable Windows Defender/UAC, never uninstall the user's original Chrome/Edge/Firefox browser, and never delete `OneDrive` until file migration confirms `0` remaining user files.
5. After completion, present the verified **Before vs After** metrics (`Final_Report.md`) and ask the user to perform one clean restart.

# Claude Code Instructions — Sovereign-WinRust

Follow **`AGENTS.md`** in the repository root as your complete, authoritative execution specification.

## Quick Summary for Claude Code
1. **Always communicate with the user in Arabic (العربية)** while keeping all repository edits/code in English.
2. Start immediately by running `.\scripts\01-Audit-Machine.ps1` (read-only) to inspect the user's exact Windows machine, hardware, OEM vendor, drives, OneDrive folder redirection, and browser profiles.
3. Present the Arabic diagnostic report clearly, then run `.\Invoke-SovereignSetup.ps1` (elevated via `gsudo` or Admin PowerShell) to execute the full Zero-Format, 100% Pure-Rust Sovereign Transformation with zero data loss.
4. Strictly enforce all 6 Safety Guardrails listed in `AGENTS.md` (never delete Chrome, never delete OneDrive before verifying 0 remaining user files, never disable Windows Defender/UAC, never download WinRust outside `github.com/HuhDept/WinRust/releases`).
5. After completion, present the verified **Before vs After** metrics in Arabic and ask the user to reboot once cleanly.

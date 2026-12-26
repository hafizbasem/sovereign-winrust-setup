# Contributing to Sovereign-WinRust 🦀⚡

Thank you for helping make Windows 11 faster, cleaner, and 100% Pure-Rust!

## Core Design Principles

Before opening a Pull Request, make sure your change respects all four project pillars:

1. **WinRust-First, Zero-Overlap:** Never add an external tool that duplicates a built-in `WinRust` module (Taskbar, File Explorer, NTFS Search, Task Manager, Disk Map, Photo Viewer, Settings, Notepad, Calculator, Media Player).
2. **100% Pure-Rust Preference:** Avoid Electron, heavy .NET desktop wrappers, JVM, Python, or Go bloat where an actively maintained Pure-Rust native alternative exists.
3. **Zero-Format & Zero-Data-Loss:** Never hardcode usernames, SIDs, or drive letters (always use `Get-SovereignContext` from `scripts/00-Common.ps1`), and never delete user data or existing browsers without explicit opt-in and safety gates.
4. **English Repo, Arabic Agent UX:** Keep repository code, commits, and English docs clean in English while maintaining Arabic support in `AGENTS.md`, `01-Audit-Machine.ps1`, `06-Configure-Shell-And-Verify.ps1`, and `docs/ARABIC_GUIDE.md`.

## Local Validation Checklist

Run this PowerShell check before pushing:

```powershell
# 1. Verify syntax of all PowerShell scripts
Get-ChildItem -Filter '*.ps1' -Recurse | ForEach-Object {
    $t = $null; $e = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$t, [ref]$e)
    if ($e.Count -gt 0) { throw "Syntax error in $($_.Name): $($e.Message -join '; ')" }
}

# 2. Run read-only forensic audit smoke test
.\Invoke-SovereignSetup.ps1 -AuditOnly -HubRoot "$env:TEMP\sovereign_test"
```

## Great Ways to Contribute
- Add lightweight OEM battery/fan replacements (e.g., Dell, HP, MSI, Framework) to `scripts/04-Core-Repair-Debloat-AI-Purge.ps1`.
- Add verified `WinRust` Rhai mods or themes.
- Improve Arabic/English bilingual keyboard layout & RTL shell polish.

# GitHub Copilot Instructions — Sovereign-WinRust

- Follow the full autonomous operating protocol in `AGENTS.md`.
- Keep all code, comments, diagnostics, plans, and Before/After results in **English**.
- Never hardcode local usernames, SIDs, or drive letters — always use `Get-SovereignContext` from `scripts/00-Common.ps1`.
- Never disable Windows Defender, UAC, or delete user browsers/OneDrive files without passing the safety gates.

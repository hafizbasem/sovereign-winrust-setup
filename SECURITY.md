# Security Policy

## Supply-Chain & Binary Verification

Sovereign-WinRust treats Windows system modification with strict security guardrails:

1. **Cryptographic SHA-256 Verification:**
   - **`WinRust.exe`** is downloaded exclusively from official `github.com/HuhDept/WinRust/releases` and verified against `manifest.txt` before execution.
   - **`Altair App Store`** is downloaded exclusively from `github.com/dcryptoniun/AltairAppStore/releases` and verified against `SHA256SUMS.txt`.
   - **`Rustyard`** is downloaded exclusively from `github.com/rustyardorg/rustyard/releases` and verified against its published `.sha256` checksum.
2. **Lookalike Domain Protection:**
   - The unofficial domain `winrust.com` is blocked in `C:\Windows\System32\drivers\etc\hosts` by `scripts/04-Core-Repair-Debloat-AI-Purge.ps1`.
3. **OS Security Never Disabled:**
   - Windows Defender real-time protection, SmartScreen, UAC, and CPU mitigations remain enabled.
   - `zoicware/RemoveWindowsAI` explicitly excludes `DisableDefenderAI` and `DisableNPUDevice`.
4. **Zero-Data-Loss Gates:**
   - Existing browsers (`Chrome`, `Edge`, `Brave`, `Firefox`) are backed up intact and never uninstalled automatically.
   - `OneDrive` is only deleted after Known Folder migration verifies `0` real user files remain.

## Reporting a Vulnerability

If you discover a security bug, unsafe registry key, or broken checksum verification:
- Open a private security advisory on GitHub or report it via [GitHub Issues](https://github.com/hafizbasem/sovereign-winrust-setup/issues) with reproduction steps.
- Please do **not** include personal tokens, credentials, or private user paths in issue logs.

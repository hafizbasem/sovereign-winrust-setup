# Sovereign-WinRust Formal Policy Workspace (Blood `v0.0.30`)

This package formally encodes and verifies the non-negotiable invariants of **Sovereign-WinRust** using the **Blood** programming language (`anomalyco/blood`, verified on `v0.0.30`).

## Why Blood + Rust Together?

| Layer | Best Tool | Reason |
| :--- | :--- | :--- |
| **Pure Policy Specs, FSMs, Config Validators & AI-Generated CLIs** | **Blood (`caps: []`)** | Sub-second checks (`blood check`), no lifetime annotation overhead, `@sealed` domain types, typed effects, compiler-enforced zero host capabilities (`caps: []`), and built-in deterministic VM tests. |
| **Windows Shell (`WinRust`), Win32 Hooks, Cryptography, TLS & Secret Vaults** | **Rust (`1.101+`)** | Mature audited crates, zero-overhead Win32 bindings, and production-hardened crypto/TLS (upstream Blood explicitly marks `std.crypto` / `pkg/tls` pre-alpha and unaudited before `1.0`). |

## Run Verification

```powershell
cd blood/sovereign-policy
blood check
blood lint
blood test --engine vm
```

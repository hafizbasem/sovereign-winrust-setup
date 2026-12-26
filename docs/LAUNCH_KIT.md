# Launch & Distribution Kit — Sovereign-WinRust

Ready-to-use launch posts and final 60-second GitHub polish steps to maximize visibility across Reddit, Hacker News, X, Discord, and Awesome Lists.

---

## 1. One-Click Final Setting on GitHub (Takes 15 Seconds)
GitHub's API does not allow uploading Open Graph images programmatically, so upload the pre-rendered **`1280x640`** social card once in your browser:
1. Open **https://github.com/hafizbasem/sovereign-winrust-setup/settings**
2. Scroll to **Social preview** -> click **Edit** -> **Upload an image...**
3. Select `docs/assets/social-preview.png` from this repository.

---

## 2. Hacker News (`Show HN`)
- **Title:** `Show HN: Sovereign-WinRust – Zero-format, WinRust-first Pure-Rust Windows 11 setup`
- **URL:** `https://github.com/hafizbasem/sovereign-winrust-setup`
- **First Comment:**
  > Built this after transforming a 16 GB Windows 11 laptop without formatting and realizing friends wanted the exact same zero-bloat Pure-Rust stack without risking their browser sessions or OneDrive-redirected Desktop/Documents folders.
  >
  > Key design choices:
  > - **WinRust-First, Zero-Overlap:** WinRust owns the shell, Oxid Liquid Glass dock, Dynamic Island, single-window tabbed Explorer (with auto folder sizes), NTFS search, and Task Manager speed switches. External Rust tools (Altair App Store, Rustyard, Krokiet, Sniffnet, rustic, ouch, sendme, Rio, Starship, delta, Yaak) only fill gaps outside WinRust.
  > - **Safety-first:** Never disables Windows Defender, SmartScreen, UAC, or NPU. Creates Restore Points, backs up all browser profiles (preserving IndexedDB/WhatsApp Web) without uninstalling the user's original browser, and enforces a 0-file safety gate before OneDrive removal.
  > - **AI-Agent Native:** Includes `AGENTS.md` / `CLAUDE.md` / `GEMINI.md` so you can drop the repo into OpenCode, Antigravity, Claude Code, Codex, or Cursor to audit and run autonomously.
  >
  > Happy to hear feedback on OEM support (currently auto-handles Huawei via HwCharge 8 KB BIOS task, ASUS via G-Helper, and Lenovo via Legion Toolkit) or any Pure-Rust replacements we missed.

---

## 3. Reddit (`r/windows11`, `r/rust`, `r/debloat`, `r/opensource`)
- **Title:** `I built a zero-format, WinRust-first 100% Pure-Rust Windows 11 setup (Oxid Liquid Glass + Dynamic Island + Fences + Zero Data Loss) — works standalone or autonomously via AI agents`
- **Attach:** `docs/assets/hero-showcase.png`
- **Body highlights:** Link to https://github.com/hafizbasem/sovereign-winrust-setup, share the measured Before vs After numbers (`-1.4 GB` legacy shell RAM, `+12.1 GB` C: space reclaimed, `514 MB -> 0 MB` Huawei bloat via 8 KB BIOS battery limit, `60Hz -> 120Hz` auto-upgrade, `0` OneDrive/Copilot/CoreAI packages remaining while keeping Defender & NPU 100% ON).

---

## 4. Awesome Lists & Communities to Submit
- **WinRust Discord Showcase:** Share `docs/assets/hero-showcase.png` and link the repo as an automated zero-format onboarding suite for WinRust.
- **Awesome Windows / Awesome Rust Desktop Apps:** Open a clean PR linking `https://github.com/hafizbasem/sovereign-winrust-setup`.

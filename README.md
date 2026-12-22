<h1 align="center">
  <img loading="lazy" src="readme-res/banner.png"/>
</h1>
<p align="center">
  <a href="https://github.com/pernylrtom/UN1CA/blob/Un1ca/LICENSE"><img loading="lazy" src="https://img.shields.io/github/license/pernylrtom/UN1CA?style=for-the-badge&logo=github"/></a>
  <a href="https://github.com/pernylrtom/UN1CA/commits/Un1ca"><img loading="lazy" src="https://img.shields.io/github/last-commit/pernylrtom/UN1CA/Un1ca?style=for-the-badge"/></a>
  <a href="https://github.com/pernylrtom/UN1CA/stargazers"><img loading="lazy" src="https://img.shields.io/github/stars/pernylrtom/UN1CA?style=for-the-badge"/></a>
</p>
<p align="center">UN1CA <i>(/ˈu.ni.ka/)</i> — custom firmware for <b>Samsung Galaxy S21 FE 5G (Exynos 2100, r9s / SM-G990E)</b> on <b>One UI 8.0 / Android 16</b>.</p>

<p align="center">
  <a href="https://github.com/salvogiangri/UN1CA/discussions">🚀 Discussions</a>
  •
  <a href="https://t.me/unicarom">💬 Telegram</a>
</p>

# What is UN1CA?

UN1CA is a work-in-progress custom firmware for Samsung Galaxy devices, designed to provide a refined, optimized and more rich One UI experience.

This fork (`pernylrtom/UN1CA`, branch `Un1ca`) contains the complete **r9s / SM-G990E** build:

| Component | Version | Notes |
|-----------|---------|-------|
| Base firmware | G990EXXSPHZL1 (One UI 8.0, Nov 2026 patch) | Samsung ODIN |
| Kernel | Floppy v2.0.0 (BakaSU + SUSFS, Linux 5.10) | Root via KernelSU |
| Companion | FloppyCompanion v1.1.1 (WebUI, 25+ Apex toggles) | Embedded in zip |
| GPU driver | Vulkan Mali-G78 r49p1 | Exynos_Valhall_GPUDriver |
| Recovery | OrangeFox R12.0 (unofficial) | Embedded in recovery partition |
| APEX mods | 30+ system-level mods | `target/r9s/mods/` |
| Signing | `aosp_testkey` (unsigned zip available) | Local keys |

## Quick start — build

```bash
# Clone the fork
git clone https://github.com/pernylrtom/UN1CA.git -b Un1ca
cd UN1CA

# Source the environment
source buildenv.sh r9s

# Run the build (firmware AP tar.md5 required)
./build_unica_floppy_r9s.sh --firmware /path/to/G990EXXSPHZL1.zip
```

### Required external assets (set via `--*` flags or env vars in `config/build.conf`)

| Asset | Default path | CLI flag |
|-------|-------------|----------|
| Samsung firmware AP tar.md5 | *(required)* | `--firmware` |
| Floppy kernel zip v2.0.0 | `~/Downloads/.../Floppy_v2.0.0-BakaSU-SUSFS-exynos2100-...zip` | `--floppy-zip` |
| Vulkan driver r49p1 | `~/Documents/Exynos_Valhall_GPUDriver-r49p1-....zip` | `--vulkan-zip` |
| OrangeFox R12.0 | `~/Documents/OrangeFox-R12.0_3_A12-Unofficial-r9s.zip` | `--recovery-zip` |
| FloppyCompanion v1.1.1 | *(optional)* | `--companion-zip` |
| Output zip | `out/UN1CA_r9s_apex_YYYYMMDD.zip` | `--output` |

Configuration is loaded from `config/build.conf` and can be overridden via environment variables (e.g. `UNICA_FLOPPY_ZIP=...`).

## Flashing

1. **Unlock bootloader** (required).
2. Boot into **OrangeFox Recovery**.
3. Install → select the UN1CA zip → swipe to flash.
4. **Wipe data recommended** on first boot.
5. After boot: open **KernelSU Manager → WebUI** to manage root and Apex toggles.
6. FloppyCompanion is embedded; also flashable separately from `FloppyCompanion.zip`.

## ⚠️ Warnings

- **Bootloader must be unlocked** before flashing.
- **Knox e-fuse is already burnt** — Samsung Pay, Wallet, Secure Folder will not work.
- **Anti-rollback bit 25** is set after flashing — you **cannot downgrade** to an older firmware.
- Zip is signed with **testkey**, not the official Samsung key.
- No physical device testing available — first boot is at your own risk.

## Repository

- Fork: https://github.com/pernylrtom/UN1CA (branch `Un1ca`)
- Upstream: https://github.com/salvogiangri/UN1CA (branch `sixteen`)
- CI: `.github/workflows/build-un1ca-r9s.yml` (manual self-hosted run required)

## Licensing

GPL-3.0-or-later. See `LICENSE`. External dependencies may be under different licenses (see upstream README).

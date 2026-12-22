# UN1CA r9s / SM-G990E — One UI 8.0 (Android 16) Build

This branch (`Un1ca` in `pernylrtom/UN1CA`) contains the complete UN1CA APEX firmware build for **Samsung Galaxy S21 FE 5G (Exynos 2100, r9s / SM-G990E)** running **One UI 8.0 / Android 16** with the November 2026 security patch.

## What's included

| Component | Version | Source |
|-----------|---------|--------|
| Base firmware | G990EXXSPHZL1 (One UI 8.0, Nov 2026) | Samsung ODIN |
| Kernel | Floppy v2.0.0 (BakaSU + SUSFS, Linux 5.10) | FlopKernel-Series/flop_exynos2100_kernel-5.10 |
| Root / KernelSU | BakaSU via Floppy kernel | Floppy kernel zip |
| Companion | FloppyCompanion v1.1.1 (WebUI, 25+ Apex toggles) | Local build |
| GPU driver | Vulkan Mali-G78 r49p1 | Exynos_Valhall_GPUDriver-r49p1 |
| Recovery | OrangeFox R12.0 (unofficial) | OrangeFox-R12.0_3_A12-Unofficial-r9s |
| APEX mods | 30+ system-level modifications | `target/r9s/mods/` |
| Signing | aosp_testkey (unsigned zip available) | Local keys |

## Build entrypoint

```bash
# From the UN1CA repo root:
./build_unica_floppy_r9s.sh --firmware /path/to/G990EXXSPHZL1.zip [options]
```

Options:
- `--firmware <path>` — Path to Samsung firmware AP tar.md5 (required)
- `--floppy-zip <path>` — Floppy kernel zip (default: bundled path)
- `--companion-zip <path>` — FloppyCompanion zip
- `--vulkan-zip <path>` — Vulkan driver zip
- `--recovery-zip <path>` — OrangeFox recovery zip
- `--output <path>` — Final flashable zip path
- `--no-apex` — Skip APEX mod integration
- `--skip-verify` — Skip post-build zip verification

Configuration is loaded from `config/build.conf` (can be overridden via environment variables).

## Output

The build produces a single flashable zip:
- `out/UN1CA_r9s_apex_YYYYMMDD.zip` — signed (testkey), flashable via OrangeFox
- If `signapk.jar` is unavailable (offline Maven), an unsigned zip is left in `out/build_tmp/rom_unsigned.zip`

## Flashing

1. Boot into OrangeFox Recovery (unlocked bootloader required).
2. Install → select the UN1CA zip → swipe to flash.
3. **Wipe data recommended** on first boot.
4. After boot: open **KernelSU Manager → WebUI** to manage root and Apex toggles.
5. FloppyCompanion is embedded in the zip; also available as a standalone flashable.

## ⚠️ Warnings

- **Bootloader must be unlocked** before flashing.
- **Knox e-fuse is already burnt** — Samsung Pay, Wallet, Secure Folder will not work.
- **Anti-rollback bit 25** is set after flashing — you cannot downgrade to an older firmware version.
- This zip is signed with **testkey**, not the official Samsung key.
- No physical device testing available — first boot is at your own risk.

## Repository

- Fork: https://github.com/pernylrtom/UN1CA (branch `Un1ca`)
- Upstream: https://github.com/salvogiangri/UN1CA (branch `sixteen`)
- CI: `.github/workflows/build-un1ca-r9s.yml` (manual self-hosted run required)

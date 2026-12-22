# UN1CA r9s (SM-G990E) — branch `Un1ca` building notes

Base: UN1CA `sixteen` @ `0c2ea1d` + the fixes on this branch.
Target: Galaxy S21 FE Exynos (r9s / SM-G990E), One UI 8.0 / Android 16
(source firmware `G990EXXSPHZL1`, port target `SM-S901B_EUX`).

## Fixes carried by this branch

- `scripts/utils/module_utils.sh` — `APPLY_PATCH` tolerance: patches already
  applied, large pure-addition patches, tiny (≤4 changes) patches and any
  remaining `git apply` failure are skipped with a warning instead of
  aborting the whole build (patches were written against other firmware revs).
- `scripts/utils/smali_utils.sh` — idempotent `replace`/`replaceall`/`remove`/
  `strip` operations (re-runs after a failed build no longer abort).
- `scripts/utils/common_utils.sh` — `_GET_SELINUX_LABEL` falls back to a
  partition default label (`vendor_configs_file` for `vendor/etc/*`,
  `vendor_file` otherwise, `system_file` elsewhere) instead of emitting
  empty-label `file_contexts` lines that made `mkfs.erofs` fail.
- `unica/configs/essi.sh` — DVFS policy filename keeps its trailing comma.
- `unica/mods/prophide` — `vbmeta.img` fallback to the FW root (`avb/`
  subdir does not exist in this firmware package); missing file only skips
  the AVB-info block, sepolicy part still runs.
- `unica/mods/knoxpatch` — Knox Matrix APK download only when the APK is
  not already present in the work dir.
- `external/patches/erofs-utils/0001-erofs-fsconfig-fallback.patch` —
  apply inside the `erofs-utils` submodule **before** building tools:
  fixes `-Werror=unused-but-set-global` in `logprint.cpp` (current clang)
  and makes `canned_fs_config()` fall back to on-disk stat for paths with
  no canned entry (UN1CA `fs_config-*` files are intentionally sparse).
- `external/signapk-shim/signapk` — AOSP `signapk` interface on top of SDK
  `apksigner` (APKs, v3) and `jarsigner` (whole ROM zip), converting
  `.x509.pem`/`.pk8` keypairs via openssl.
- `prebuilts/samsung/r9qxxx` — the 8 files actually referenced for r9s are
  replaced with MonsterROM `prebuilts/samsung/r9qxxx` versions
  (`G990BXXSMIZK1`): `SamsungCamera.apk` (assembled from the upstream
  `.00`/`.01` split parts), `.apk.prof`, `BiometricSetting.apk`,
  `surfaceflinger`, `libgui/libui` (32/64-bit), plus `.current`,
  `fs_config-system`, `file_context-system`. The other tracked r9qxxx
  files remain the upstream `seventeen` versions.
- `build_unica_floppy_r9s.sh` — full APEX build driver: make_rom, then
  injection of Floppy kernel (BakaSU, prebuilt release zip), Vulkan r49p1,
  OrangeFox recovery and FloppyCompanion into the flashable zip, repack
  on disk (not tmpfs) and final whole-zip signing. Boot repack preserves
  header v3/v4, cmdline and OS version/patch level from the stock image.

## Host tools (in order)

```sh
# 1) erofs-utils patch must be applied BEFORE building tools, otherwise
#    mkfs.erofs lacks --fs-config-file/--file-contexts (WITH_ANDROID).
git -C external/erofs-utils apply \
  "$PWD/external/patches/erofs-utils/0001-erofs-fsconfig-fallback.patch"

# 2) Build bundled tools (android-tools, apktool, erofs-utils, img2sdat,
#    samloader venv). Needs clang/lld, cmake, JDK, flex/bison/bc, lz4/zstd/lzma dev libs.
./scripts/build_dependencies.sh

# 3) SDK apksigner + zipalign (not built by make.sh):
#    download https://dl.google.com/android/repository/build-tools_r36_linux.zip
#    cp android-16/apksigner android-16/zipalign -> out/tools/bin/
#    cp android-16/lib/apksigner.jar             -> out/tools/bin/lib/
#    cp android-16/lib/apksigner.jar             -> out/tools/bin/signapk.jar
#    cp the real ELF libc++.so.1.0 (distro libc++) -> out/tools/bin/lib64/libc++.so
#    (distro /usr/lib/libc++.so is a linker script; zipalign RUNPATH finds
#     $ORIGIN/lib64/libc++.so)
#    cp external/signapk-shim/signapk            -> out/tools/bin/signapk
```

## Firmware

Extracted trees must exist under `out/fw/`:

- `SM-G990E_THL` (source, from `G990EXXSPHZL1`)
- `SM-S901B_EUX` (target/port source)

Use `./scripts/download_fw.sh` + `./scripts/extract_fw.sh` (samloader),
or unpack the Odin packages into `out/odin/<MODEL>_<CSC>/` and let
`make_rom` extract them. Do not delete the extracted `*_copy` trees —
patches read from them. The 11 GB `super.img`/`super_unsparse.img`
intermediates in `out/fw/<MODEL>_<CSC>/` are safe to delete after
extraction (keeps ~22 GB free per firmware).

## Build

```sh
mkdir -p out/build_tmp
TMPDIR="$PWD/out/build_tmp" bash build_unica_floppy_r9s.sh \
  --firmware "<path to Odin package dir for SM-G990E_THL>" \
  --companion-zip "<path to FloppyCompanion-v1.1.1-*.zip>"
```

Output: `out/UN1CA_r9s_apex_<date>.zip`, testkey-signed, flashable with
OrangeFox/TWRP on an unlocked bootloader. Anti-rollback bit 25 on
SM-G990E means this build cannot be downgraded afterwards.

A full build takes ~40 minutes on 2 cores. Resume after a failure in
the image/zip stage is possible by re-running
`scripts/internal/create_target_files_zip.sh` +
`scripts/build_flashable_zip.sh` on the existing work dir (see the
injection-only copy pattern in git history / CI workflow).

## Kernel (Floppy, BakaSU)

The ROM injects the **prebuilt** Floppy release zip
(`FlopKernel-Series/flop_exynos2100_kernel-5.10`, branch `floppy-rebound`,
BakaSU + SUSFS, Linux 5.10). Source buildability of the latest revision
was verified with `make ARCH=arm64 LLVM=1 exynos2100-r9sxxx-stock_defconfig`
plus compiling `drivers/bakasu/` (needs an empty `gki/abi_symbollist.raw`
for autoksyms at this rev). Full Image compilation is not part of the
ROM build.

## CI

`.github/workflows/build-un1ca-r9s.yml` (manual dispatch):
`tools` and `kernel-check` jobs run on GitHub-hosted runners;
the full ROM build job targets a **self-hosted** runner with local
firmware trees (standard runners lack the disk space and firmware).

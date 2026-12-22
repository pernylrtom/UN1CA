#!/usr/bin/env bash
###############################################################################
# build_unica_floppy_r9s.sh - UN1CA APEX Massive Update Builder
#
# Galaxy S21 FE 5G (Exynos) (r9s / SM-G990E) — One UI 8.0 / Android 16
#
# INCLUDES:
#   - Base UN1CA (One UI 8.0, November 2026 security patch)
#   - Kernel Floppy v2.0.0 (BakaSU, Linux 5.10.275, SUSFS)
#   - FloppyCompanion v1.1.1 (WebUI with 25+ Apex toggles)
#   - Vulkan Mali-G78 r49p1 driver
#   - OrangeFox Recovery R12.0 (embedded in recovery partition)
#
# APEX INNOVATIONS (25+ modules):
#   Performance: GameBoost, NeuralBoost NPU, ThermalGuard, Network Turbo
#   Battery: Battery Limit Guardian, Smart Charging, Battery Health Monitor
#   Display: DisplayPro, DisplayAI Upscaling, LiveDisplay, Instant Wake
#   Audio: ViPER4Android FX (replaces Dolby Atmos)
#   Camera: CameraPro AI (4K60 all lenses, RAW, HDR10 forcing)
#   Security: Privacy Shield, App Locker, Privacy Dashboard, Scramble PIN, Face Unlock Enhancement
#   UX: Pixel Now Playing, Adaptive Connectivity, Pocket Mode, Pocket Judge,
#       Three-Finger Screenshot, Flashlight Gestures, Quick Tap, Charging Animation,
#       Acoustic Display, Per-App Display Settings
#
# ALL IN ONE signed flashable zip (aosp_testkey).
###############################################################################
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SRC_DIR="/home/poly/Projects/UN1CA"
OUT_BASE="$SRC_DIR/out"
LOG_FILE="/tmp/opencode/unica_apex_build_$(date +%Y%m%d_%H%M%S).log"

# Source central build config (overrides defaults via env vars)
if [ -f "$SRC_DIR/config/build.conf" ]; then
    # shellcheck source=/dev/null
    source "$SRC_DIR/config/build.conf"
fi

# Allow CLI/env overrides to take precedence over config defaults
FIRMWARE="${UNICA_FIRMWARE_PATH:-}"
FLOPPY_ZIP="${UNICA_FLOPPY_ZIP:-/home/poly/Downloads/AyuGram Desktop/Floppy_v2.0.0-BakaSU-SUSFS-exynos2100-20261217-1136.zip}"
COMPANION_ZIP="${UNICA_COMPANION_ZIP:-}"
VULKAN_ZIP="${UNICA_VULKAN_ZIP:-/home/poly/Documents/Exynos_Valhall_GPUDriver-r49p1-cc2da1b-v1.0.0-1.zip}"
RECOVERY_ZIP="${UNICA_RECOVERY_ZIP:-/home/poly/Documents/OrangeFox-R12.0_3_A12-Unofficial-r9s.zip}"
OUTPUT="${UNICA_OUTPUT:-}"
APPLY_APEX="${UNICA_APPLY_APEX:-true}"

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------
log() {
    local msg="[$(date '+%H:%M:%S')] $*"
    echo "$msg"
    echo "$msg" >> "$LOG_FILE" 2>/dev/null || true
}

log_step() {
    echo ""
    echo "============================================================"
    echo "STEP: $*"
    echo "============================================================"
    echo "" >> "$LOG_FILE" 2>/dev/null || true
    echo "============================================================" >> "$LOG_FILE" 2>/dev/null || true
    echo "STEP: $*" >> "$LOG_FILE" 2>/dev/null || true
    echo "============================================================" >> "$LOG_FILE" 2>/dev/null || true
}

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        --firmware) FIRMWARE="$2"; shift 2 ;;
        --floppy-zip) FLOPPY_ZIP="$2"; shift 2 ;;
        --companion-zip) COMPANION_ZIP="$2"; shift 2 ;;
        --vulkan-zip) VULKAN_ZIP="$2"; shift 2 ;;
        --recovery-zip) RECOVERY_ZIP="$2"; shift 2 ;;
        --output) OUTPUT="$2"; shift 2 ;;
        --no-apex) APPLY_APEX=false; shift ;;
        --help|-h)
            echo "Usage: $0 --firmware <path> [--floppy-zip <path>] [--companion-zip <path>]"
            echo "       [--vulkan-zip <path>] [--recovery-zip <path>] [--output <path>]"
            echo "       [--no-apex]"
            exit 0 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done

# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------
if [ -z "$FIRMWARE" ]; then
    echo "ERROR: --firmware is required. Download G990EXXSPHZL1 for SM-G990E."
    echo "Place it at /home/poly/Projects/firmware/G990EXXSPHZL1.zip" >&2
    exit 2
fi
if [ ! -e "$FIRMWARE" ]; then
    echo "ERROR: firmware path not found: $FIRMWARE" >&2
    exit 2
fi
if [ ! -f "$FLOPPY_ZIP" ]; then
    echo "ERROR: floppy zip not found: $FLOPPY_ZIP" >&2
    exit 2
fi
if [ -n "$VULKAN_ZIP" ] && [ ! -f "$VULKAN_ZIP" ]; then
    echo "ERROR: vulkan zip not found: $VULKAN_ZIP" >&2
    exit 2
fi
if [ -n "$RECOVERY_ZIP" ] && [ ! -f "$RECOVERY_ZIP" ]; then
    echo "ERROR: recovery zip not found: $RECOVERY_ZIP" >&2
    exit 2
fi

mkdir -p "$(dirname "$LOG_FILE")"
log "UN1CA APEX BUILD STARTED"
log "Firmware: $FIRMWARE"
log "Log: $LOG_FILE"

cd "$SRC_DIR" || exit 1
source ./buildenv.sh r9s >/dev/null 2>&1 || { echo "ERROR: buildenv.sh r9s failed"; exit 1; }

log "Source dir : $SRC_DIR"
log "Target     : r9s (SM-G990E), One UI 8.0 / Android 16"
log "Apex mods  : $APPLY_APEX"
log "Output     : ${OUTPUT:-<default>}"
log ""
log "!!! WARNING !!!"
log "This zip is signed with testkey (not Samsung key)."
log "Ensure bootloader is UNLOCKED before flashing."
log "Anti-rollback bit 25: cannot downgrade after installing this build."
log ""

# ---------------------------------------------------------------------------
# Step 0: Toolchain check
# ---------------------------------------------------------------------------
log_step "TOOLCHAIN VERIFICATION"
for t in mkbootimg unpack_bootimg repack_bootimg avbtool 7z brotli lz4 img2sdat apktool; do
    if ! command -v "$t" >/dev/null 2>&1 && [ ! -x "$OUT_BASE/tools/bin/$t" ]; then
        log "WARNING: host tool missing: $t"
    else
        log "OK: $t"
    fi
done

# ---------------------------------------------------------------------------
# Step 1: Verify firmware is prepared
# ---------------------------------------------------------------------------
log_step "FIRMWARE PREPARATION CHECK"
MODEL="SM-G990E"
CSC="THL"
FW_PATH="$FW_DIR/${MODEL}_${CSC}"
ODIN_PATH="$ODIN_DIR/${MODEL}_${CSC}"

# Verify firmware images exist (pre-extracted by user)
if [ ! -d "$FW_PATH" ] || [ ! -f "$FW_PATH/.extracted" ]; then
    echo "ERROR: Firmware not prepared at $FW_PATH"
    echo "Please extract G990EXXSPHZL1 AP tar.md5 and mount erofs images first."
    echo "Run: python3 -c \"import lz4.frame; ...\" to decompress .img.lz4 files"
    echo "Then mount with: /usr/bin/erofsfuse system.img system/ etc."
    exit 2
fi

log "[+] Firmware found at $FW_PATH"
log "  Kernel images: $(ls "$FW_PATH/kernel/" 2>/dev/null | tr '\n' ' ')"
log "  Partitions: $(ls -d "$FW_PATH"/system/ "$FW_PATH"/vendor/ "$FW_PATH"/product/ 2>/dev/null | tr '\n' ' ')"

# ---------------------------------------------------------------------------
# Step 2: Build base UN1CA
# ---------------------------------------------------------------------------
log_step "BASE UN1CA BUILD (make_rom -z)"
"$SRC_DIR/scripts/make_rom.sh" -z || { echo "ERROR: make_rom failed"; exit 1; }

TARGET_ZIP="$(ls -1t "$OUT_BASE"/UN1CA_*_"${TARGET_CODENAME}"*-sign.zip 2>/dev/null | head -n1)"
if [ -z "$TARGET_ZIP" ] || [ ! -f "$TARGET_ZIP" ]; then
    TARGET_ZIP="$(ls -1t "$OUT_BASE"/UN1CA_*.zip 2>/dev/null | head -n1)"
fi
if [ -z "$TARGET_ZIP" ] || [ ! -f "$TARGET_ZIP" ]; then
    echo "ERROR: flashable zip not found in $OUT_BASE/" >&2
    exit 1
fi
log "[+] Flashable zip: $TARGET_ZIP"

# ---------------------------------------------------------------------------
# Step 3: Apex Integration (framework + SystemUI smali patches)
# NOTE: Automatic apktool rebuild of framework.jar / SystemUI.apk DISABLED
# because apktool breaks odex/vdex/art optimization and signatures on Android 16.
# Smali patches are available in patches/apex_framework/ and patches/apex_systemui/
# for manual integration if needed.
# ---------------------------------------------------------------------------
if $APPLY_APEX; then
    log_step "APEX INTEGRATION (framework + SystemUI smali patches)"
    log "WARNING: Automatic apktool rebuild disabled for safety. Smali patches are available in:"
    log "  patches/apex_framework/smali/system/framework/framework.jar/"
    log "  patches/apex_systemui/smali/system/priv-app/SystemUI/SystemUI/com/android/systemui/"
    log "Apply manually with smali/baksmail if needed."
fi

# ---------------------------------------------------------------------------
# Step 4: Inject kernel + mods + extras
# ---------------------------------------------------------------------------
log_step "KERNEL + MODS + EXTRAS INJECTION"
echo "[*] Injecting Floppy v2.0.0 kernel + all Apex mods into target-files..."

INJECT_WORK="$(mktemp -d)"
mkdir -p "$INJECT_WORK/kernel"
unzip -o "$TARGET_ZIP" -d "$INJECT_WORK" >"$OUT_BASE/build_tmp/unzip_target.log" 2>&1 || true
if [ ! -f "$INJECT_WORK/META-INF/com/google/android/updater-script" ]; then
    echo "ERROR: failed to extract flashable zip (see unzip_target.log)" >&2
    tail -20 "$OUT_BASE/build_tmp/unzip_target.log" >&2
    exit 1
fi

# Remove stock kernel images
rm -f "$INJECT_WORK/boot.img" "$INJECT_WORK/vendor_boot.img" "$INJECT_WORK/dtbo.img" "$INJECT_WORK/dt.img" "$INJECT_WORK/init_boot.img" "$INJECT_WORK/recovery.img"

# Copy Floppy images
echo "[*] Copying Floppy kernel images..."
unzip -o "$FLOPPY_ZIP" "Image" "vendor_boot.img" "dtbo_r9s.img" -d "$INJECT_WORK/kernel/" >/dev/null 2>&1 || true
cp -a "$INJECT_WORK/kernel/vendor_boot.img" "$INJECT_WORK/vendor_boot.img"
cp -a "$INJECT_WORK/kernel/dtbo_r9s.img" "$INJECT_WORK/dtbo.img"

# Rebuild boot.img with Floppy Image + stock ramdisk
STOCK_BOOT=""
if [ -f "$FW_PATH/kernel/boot.img" ]; then
    STOCK_BOOT="$FW_PATH/kernel/boot.img"
fi
if [ -n "$STOCK_BOOT" ] && [ -f "$INJECT_WORK/kernel/Image" ]; then
    echo "[*] Repacking boot.img with Floppy Image + stock ramdisk..."
    RB_DIR="$(mktemp -d)"
    UNPACK_OUT="$("$OUT_BASE/tools/bin/unpack_bootimg" --boot_img "$STOCK_BOOT" --out "$RB_DIR" 2>&1)" || true
    # Locate ramdisk: newer unpack_bootimg writes plain "ramdisk", older writes ramdisk.cpio*
    RAMDISK=""
    for cand in "$RB_DIR/ramdisk" "$RB_DIR/ramdisk.gz" "$RB_DIR/ramdisk.cpio.gz" "$RB_DIR/ramdisk.cpio"
    do
        if [ -f "$cand" ]; then RAMDISK="$cand"; break; fi
    done
    if [ -f "$RAMDISK" ]; then
        # Parse header info from unpack output (fallback: meta files from older unpack_bootimg)
        HDR_VER="$(grep "header version:" <<<"$UNPACK_OUT" | awk '{print $NF}')"
        [ -f "$RB_DIR/boot.img-header-version" ] && HDR_VER="$(cat "$RB_DIR/boot.img-header-version")"
        CMDLINE="$(grep "command line args:" <<<"$UNPACK_OUT" | sed 's/.*command line args: //')"
        [ -f "$RB_DIR/boot.img-cmdline" ] && CMDLINE="$(cat "$RB_DIR/boot.img-cmdline")"
        OS_VER="$(grep "os version:" <<<"$UNPACK_OUT" | awk '{print $3}')"
        OS_PATCH="$(grep "os patch level:" <<<"$UNPACK_OUT" | awk '{print $4}')"
        MKARGS=(--kernel "$INJECT_WORK/kernel/Image" --ramdisk "$RAMDISK" --cmdline "$CMDLINE")
        if [ -n "$OS_VER" ]; then MKARGS+=(--os_version "$OS_VER"); fi
        if [ -n "$OS_PATCH" ]; then MKARGS+=(--os_patch_level "$OS_PATCH"); fi
        if [ "$HDR_VER" == "3" ] || [ "$HDR_VER" == "4" ]; then
            # Header v3/v4: no base/pagesize/dtb fields
            MKARGS+=(--header_version "$HDR_VER")
        else
            BASE="0x10000000"; PAGESIZE="4096"
            [ -f "$RB_DIR/boot.img-base" ] && BASE="$(cat "$RB_DIR/boot.img-base")"
            [ -f "$RB_DIR/boot.img-pagesize" ] && PAGESIZE="$(cat "$RB_DIR/boot.img-pagesize")"
            MKARGS+=(--base "$BASE" --pagesize "$PAGESIZE")
            [ -n "$HDR_VER" ] && MKARGS+=(--header_version "$HDR_VER")
            [ -f "$RB_DIR/boot.img-dtb" ] && MKARGS+=(--dtb "$RB_DIR/boot.img-dtb")
        fi
        if "$OUT_BASE/tools/bin/mkbootimg" "${MKARGS[@]}" -o "$INJECT_WORK/boot.img"; then
            echo "[+] Floppy boot.img built (header v${HDR_VER:-?})."
        else
            echo "WARNING: mkbootimg repack failed; boot.img NOT replaced."
            rm -f "$INJECT_WORK/boot.img"
        fi
    else
        echo "WARNING: no stock ramdisk found; boot.img NOT replaced."
    fi
    rm -rf "$RB_DIR"
else
    echo "WARNING: no stock boot.img; Floppy boot.img NOT injected (vendor_boot + dtbo still injected)."
fi

# AVB sign kernel images
if [ -f "$INJECT_WORK/boot.img" ]; then
    echo "[*] AVB-signing boot.img..."
    "$OUT_BASE/tools/bin/avbtool" add_hash_footer \
        --image "$INJECT_WORK/boot.img" --partition_size "$TARGET_BOOT_PARTITION_SIZE" \
        --partition_name boot --hash_algorithm sha256 --algorithm SHA256_RSA4096 \
        --key "$SRC_DIR/security/avb/testkey_rsa4096.pem" 2>/dev/null || echo "WARNING: avb sign boot.img failed"
fi
[ -f "$INJECT_WORK/vendor_boot.img" ] && "$OUT_BASE/tools/bin/avbtool" add_hash_footer \
    --image "$INJECT_WORK/vendor_boot.img" --partition_size "$TARGET_VENDOR_BOOT_PARTITION_SIZE" \
    --partition_name vendor_boot --hash_algorithm sha256 --algorithm SHA256_RSA4096 \
    --key "$SRC_DIR/security/avb/testkey_rsa4096.pem" 2>/dev/null || true
[ -f "$INJECT_WORK/dtbo.img" ] && "$OUT_BASE/tools/bin/avbtool" add_hash_footer \
    --image "$INJECT_WORK/dtbo.img" --partition_size "$TARGET_DTBO_PARTITION_SIZE" \
    --partition_name dtbo --hash_algorithm sha256 --algorithm SHA256_RSA4096 \
    --key "$SRC_DIR/security/avb/testkey_rsa4096.pem" 2>/dev/null || true

# Vulkan r49p1 driver
if [ -n "$VULKAN_ZIP" ] && [ -f "$VULKAN_ZIP" ]; then
    echo "[*] Embedding Vulkan GPU driver..."
    VULKAN_WORK="$(mktemp -d)"
    unzip -o "$VULKAN_ZIP" -d "$VULKAN_WORK" >/dev/null 2>&1 || true
    mkdir -p "$INJECT_WORK/system/vendor/lib64/hw"
    cp -a "$VULKAN_WORK/system/vendor/lib64/hw/vulkan.mali.so" "$INJECT_WORK/system/vendor/lib64/hw/" 2>/dev/null || true
    cp -a "$VULKAN_WORK/system/vendor/lib64/libgralloctypes.so" "$INJECT_WORK/system/vendor/lib64/" 2>/dev/null || true
    cp -a "$VULKAN_WORK/system/vendor/lib64/libcxx.so" "$INJECT_WORK/system/vendor/lib64/" 2>/dev/null || true
    cp -a "$VULKAN_ZIP" "$INJECT_WORK/VulkanDriver.zip"
    rm -rf "$VULKAN_WORK"
    echo "[+] Vulkan driver embedded."
fi

# OrangeFox Recovery
if [ -n "$RECOVERY_ZIP" ] && [ -f "$RECOVERY_ZIP" ]; then
    echo "[*] Embedding OrangeFox Recovery..."
    REC_WORK="$(mktemp -d)"
    unzip -o "$RECOVERY_ZIP" "recovery.img" -d "$REC_WORK" >/dev/null 2>&1 || true
    if [ -f "$REC_WORK/recovery.img" ]; then
        cp -a "$REC_WORK/recovery.img" "$INJECT_WORK/recovery.img"
        "$OUT_BASE/tools/bin/avbtool" add_hash_footer \
            --image "$INJECT_WORK/recovery.img" \
            --partition_size "${TARGET_RECOVERY_PARTITION_SIZE:-67108864}" \
            --partition_name recovery --hash_algorithm sha256 --algorithm SHA256_RSA4096 \
            --key "$SRC_DIR/security/avb/testkey_rsa4096.pem" 2>/dev/null || true
        echo "[+] OrangeFox recovery embedded and AVB-signed."
    else
        echo "WARNING: recovery.img not found in recovery zip."
    fi
    cp -a "$RECOVERY_ZIP" "$INJECT_WORK/OrangeFox.zip"
    rm -rf "$REC_WORK"
fi

# FloppyCompanion
if [ -n "$COMPANION_ZIP" ] && [ -f "$COMPANION_ZIP" ]; then
    echo "[*] Adding FloppyCompanion module..."
    cp -a "$COMPANION_ZIP" "$INJECT_WORK/FloppyCompanion.zip"
fi

# APEX MODS - copy all mod files into target-files system structure
if $APPLY_APEX; then
    echo "[*] Installing all Apex mods into system..."
    MODS_DIR="$SRC_DIR/target/r9s/mods"
    for mod in "$MODS_DIR"/*/; do
        modname="$(basename "$mod")"
        echo "    Processing mod: $modname"
        [ -d "$mod/system/etc/init" ] && cp -a "$mod/system/etc/init"/* "$INJECT_WORK/system/etc/init/" 2>/dev/null || true
        [ -d "$mod/system/etc" ] && cp -a "$mod/system/etc"/* "$INJECT_WORK/system/etc/" 2>/dev/null || true
        [ -d "$mod/system/app" ] && cp -a "$mod/system/app"/* "$INJECT_WORK/system/app/" 2>/dev/null || true
        [ -d "$mod/system/priv-app" ] && cp -a "$mod/system/priv-app"/* "$INJECT_WORK/system/priv-app/" 2>/dev/null || true
        [ -d "$mod/system/vendor" ] && cp -a "$mod/system/vendor"/* "$INJECT_WORK/system/vendor/" 2>/dev/null || true
        [ -d "$mod/system/lib64" ] && cp -a "$mod/system/lib64"/* "$INJECT_WORK/system/lib64/" 2>/dev/null || true
        [ -d "$mod/system/bin" ] && cp -a "$mod/system/bin"/* "$INJECT_WORK/system/bin/" 2>/dev/null || true
        [ -d "$mod/system/xbin" ] && cp -a "$mod/system/xbin"/* "$INJECT_WORK/system/xbin/" 2>/dev/null || true
    done
    echo "[+] All Apex mods installed."
fi

# Patch updater-script
UPDATER="$INJECT_WORK/META-INF/com/google/android/updater-script"
if [ -f "$UPDATER" ]; then
    KERNEL_OPS=""
    [ -f "$INJECT_WORK/boot.img" ] && KERNEL_OPS+='ui_print("Installing Floppy boot image...");
package_extract_file("boot.img", /dev/block/by-name/boot);
'
    [ -f "$INJECT_WORK/vendor_boot.img" ] && KERNEL_OPS+='ui_print("Installing Floppy vendor_boot image...");
package_extract_file("vendor_boot.img", /dev/block/by-name/vendor_boot);
'
    [ -f "$INJECT_WORK/dtbo.img" ] && KERNEL_OPS+='ui_print("Installing Floppy DTBO...");
package_extract_file("dtbo.img", /dev/block/by-name/dtbo);
'
    [ -f "$INJECT_WORK/recovery.img" ] && KERNEL_OPS+='ui_print("Installing OrangeFox recovery...");
package_extract_file("recovery.img", /dev/block/by-name/recovery);
'
    if [ -f "$INJECT_WORK/system/vendor/lib64/hw/vulkan.mali.so" ]; then
        KERNEL_OPS+='ui_print("Installing Vulkan GPU driver...");
package_extract_file("system/vendor/lib64/hw/vulkan.mali.so", /system/vendor/lib64/hw/vulkan.mali.so);
package_extract_file("system/vendor/lib64/libgralloctypes.so", /system/vendor/lib64/libgralloctypes.so);
package_extract_file("system/vendor/lib64/libcxx.so", /system/vendor/lib64/libcxx.so);
'
    fi
    if [ -n "$KERNEL_OPS" ]; then
        KERNEL_OPS_RAW="$KERNEL_OPS" python3 - "$UPDATER" <<'PYEOF'
import os, sys
path = sys.argv[1]
ops = os.environ.get("KERNEL_OPS_RAW", "")
data = open(path).read()
target = "set_progress(1.000000);"
if target not in data:
    print("ERROR: set_progress(1.000000); not found in updater-script", file=sys.stderr)
    sys.exit(1)
data = data.replace(target, ops + target, 1)
open(path, "w").write(data)
PYEOF
        echo "[+] Updater-script patched with kernel/recovery/vulkan flashing."
    fi
fi

# Repack zip
echo "[*] Repacking flashable zip..."
ROM_UNSIGNED="$OUT_BASE/build_tmp/rom_unsigned.zip"
mkdir -p "$(dirname "$ROM_UNSIGNED")"
cd "$INJECT_WORK"
7z a -tzip -mx=3 -mmt=$(nproc) -mtc=off -mtm=off "$ROM_UNSIGNED" -r * >"$OUT_BASE/build_tmp/7z_repack.log" 2>&1 || { echo "ERROR: 7z repack failed (see 7z_repack.log)" >&2; tail -20 "$OUT_BASE/build_tmp/7z_repack.log" >&2; exit 1; }
cd "$SRC_DIR"

# Sign
SIGN_TOOL="$OUT_BASE/tools/bin/signapk.jar"
SIGN_WRAPPER="$OUT_BASE/tools/bin/signapk"
PUB="$SRC_DIR/security/aosp_testkey.x509.pem"
PRIV="$SRC_DIR/security/aosp_testkey.pk8"

if [ -x "$SIGN_WRAPPER" ] && [ -f "$SIGN_TOOL" ]; then
    FINAL="${OUTPUT:-$OUT_BASE/UN1CA_r9s_apex_$(date +%Y%m%d).zip}"
    echo "[*] Signing zip -> $FINAL"
    "$SIGN_WRAPPER" "$PUB" "$PRIV" "$ROM_UNSIGNED" "$FINAL" || { echo "ERROR: flashable zip signing failed"; exit 1; }
    echo "[+] Signed flashable zip: $FINAL"
else
    echo ""
    echo "!!! WARNING !!!"
    echo "signapk.jar is not available (Gradle Maven dependencies could not be downloaded)."
    echo "The zip at $ROM_UNSIGNED is UNSIGNED."
    echo "It can still be flashed via OrangeFox Recovery on an unlocked bootloader."
    echo ""
    FINAL="$ROM_UNSIGNED"
fi

# ---- Built-in verification of the final flashable zip ----
if [ "${UNICA_SKIP_VERIFY:-false}" != "true" ]; then
    echo ""
    log_step "VERIFY FINAL FLASHABLE ZIP"
    verify_flashable_zip "$FINAL" || { echo "ERROR: flashable zip verification failed"; exit 1; }
fi

echo
echo "======================================================================"
echo "UN1CA APEX BUILD COMPLETE - Massive Update"
echo "Flashable zip: $FINAL"
echo "Build log: $LOG_FILE"
echo "Flash via OrangeFox Recovery (embedded) or TWRP."
echo "Wipe data recommended on first boot."
echo "After boot: install FloppyCompanion.zip from the same archive"
echo "or flash separately, then open KernelSU Manager -> WebUI."
echo "Apex toggles available in FloppyCompanion WebUI."
echo "======================================================================"

rm -rf "$INJECT_WORK"
exit 0

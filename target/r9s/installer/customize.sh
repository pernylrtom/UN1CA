BL_OK=false
CP_OK=false

# Prefer the newest BL/CP bundled with the local firmware (they match the
# AP/CSC build number MQB118533776) over the mirror's older SIGYI3/SIGYI1
# packages. Fall back to the mirror when the local files aren't available.
FW_LOCAL="${UNICA_FIRMWARE_PATH:-${FW_DIR:-}}"

fetch_bl_cp()
{
    local kind="$1"
    local local_glob mirror_url mirror_name local_file

    if [ "$kind" = "BL" ]; then
        local_glob="BL_G990EXXSPHZL1_*.tar.md5"
        mirror_url="https://github.com/UN1CA/proprietary_vendor_samsung_exynos2100/releases/download/G990EXXSIGYI3_TPA_OWO/BL_G990EXXSIGYI3_G990EXXSIGYI3_MQB100871117_REV01_user_low_ship_MULTI_CERT.tar.md5"
        mirror_name="BL_G990EXXSIGYI3_G990EXXSIGYI3_MQB100871117_REV01_user_low_ship_MULTI_CERT.tar.md5"
    else
        local_glob="CP_G990EXXSPHZL1_*.tar.md5"
        mirror_url="https://github.com/UN1CA/proprietary_vendor_samsung_exynos2100/releases/download/G990EXXSIGYI3_TPA_OWO/CP_G990EXXSIGYI1_CP31488919_MQB100762461_REV01_user_low_ship_MULTI_CERT.tar.md5"
        mirror_name="CP_G990EXXSIGYI1_CP31488919_MQB100762461_REV01_user_low_ship_MULTI_CERT.tar.md5"
    fi

    if [ -n "$FW_LOCAL" ] && [ -d "$FW_LOCAL" ]; then
        local_file="$(ls -1t "$FW_LOCAL"/$local_glob 2>/dev/null | head -n 1)"
        if [ -n "$local_file" ] && [ -f "$local_file" ]; then
            LOG "- Using local $kind package: $(basename "$local_file")"
            cp -a "$local_file" "$TMP_DIR/" && return 0
        fi
    fi

    LOG "- Downloading $mirror_name"
    DOWNLOAD_FILE "$mirror_url" "$TMP_DIR/$mirror_name"
}

if fetch_bl_cp BL; then
    BL_OK=true
else
    LOGW "Failed to obtain BL package — bootloader/vbmeta patch will be skipped"
fi

if fetch_bl_cp CP; then
    CP_OK=true
else
    LOGW "Failed to obtain CP package — modem patch will be skipped"
fi

if ! $BL_OK && ! $CP_OK; then
    LOGW "Both BL and CP downloads failed — skipping bootloader/modem/vbmeta patching entirely"
else
    while IFS= read -r f; do
    FILE_NAME="$(basename "$f")"
    LOG "- Verifying $FILE_NAME"

    FILE_NAME="${FILE_NAME%.md5}"

    # Samsung stores the output of `md5sum` at the very end of the file
    LENGTH="32" # Length of MD5 hash
    LENGTH="$((LENGTH + 2))" # 2 whitespace chars
    LENGTH="$((LENGTH + ${#FILE_NAME}))" # File name without .md5 extension
    LENGTH="$((LENGTH + 1))" # 1 newline char

    STORED_HASH="$(tail -c "$LENGTH" "$f" | cut -d " " -f 1 -s)"
    if [ ! "$STORED_HASH" ] || [[ "${#STORED_HASH}" != "32" ]]; then
        LOG "\033[0;31m! Expected hash could not be parsed\033[0m"
        return 1
    fi

    CALCULATED_HASH="$(head -c-$LENGTH "$f" | md5sum | cut -d " " -f 1 -s)"

    if [[ "$STORED_HASH" != "$CALCULATED_HASH" ]]; then
        LOG "\033[0;31m! File is damaged\033[0m"
        return 1
    fi

    FILE_NAME="$(basename "$f")"
    LOG "- Extracting $FILE_NAME"

    EVAL "cd \"$TMP_DIR\"; tar -xf \"$f\"" || return 1
    EVAL "rm \"$f\"" || return 1
done < <(find "$TMP_DIR" -type f -name "*.md5")

while IFS= read -r f; do
    LOG "- Decompressing $(basename "$f")"
    EVAL "lz4 -d --rm \"$f\" \"${f%.lz4}\"" || return 1
done < <(find "$TMP_DIR" -type f -name "*.lz4")

LOG "- Deleting modem_debug.bin"
EVAL "rm -f \"$TMP_DIR/modem_debug.bin\"" || return 1

LOG "- Patching vbmeta.img"
# https://android.googlesource.com/platform/system/core/+/refs/tags/android-15.0.0_r1/fastboot/fastboot.cpp#1129
EVAL "printf \"\x03\" | dd of=\"$TMP_DIR/vbmeta.img\" bs=1 seek=123 count=1 conv=notrunc" || return 1

unset FILE_NAME LENGTH STORED_HASH CALCULATED_HASH
fi

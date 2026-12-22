# ============================================================================
# Performance & Battery Life Optimizations (debloated edition)
# ============================================================================

# --- ART / Dalvik optimizations for max performance ---
SET_PROP "vendor" "dalvik.vm.dex2oat64.enabled" "true"
SET_PROP "vendor" "dalvik.vm.dex2oat-filter" "speed"
SET_PROP "vendor" "dalvik.vm.image-dex2oat-filter" "speed"
SET_PROP "vendor" "dalvik.vm.dex2oat-threads" "4"
SET_PROP "vendor" "dalvik.vm.boot-dex2oat-threads" "4"
SET_PROP "vendor" "dalvik.vm.usejit" "true"
SET_PROP "vendor" "dalvik.vm.jit.codecachesize" "0"
SET_PROP "vendor" "dalvik.vm.heapstartsize" "16m"
SET_PROP "vendor" "dalvik.vm.heapgrowthlimit" "256m"
SET_PROP "vendor" "dalvik.vm.heapsize" "512m"
SET_PROP "vendor" "dalvik.vm.heaptargetutilization" "0.75"
SET_PROP "vendor" "dalvik.vm.heapminfree" "4m"
SET_PROP "vendor" "dalvik.vm.heapmaxfree" "16m"

# --- Disable telemetry & diagnostics (battery + privacy) ---
SET_PROP "vendor" "ro.com.google.clientidbase" "android-samsung"
SET_PROP "vendor" "persist.sys.diag.disabled" "true"
SET_PROP "vendor" "persist.debug.wfd.enable" "0"
SET_PROP "vendor" "persist.sys.force_sw_gles" "0"

# --- Reduce logging (I/O + battery) ---
SET_PROP "vendor" "persist.logd.size" "0"
SET_PROP "vendor" "persist.logd.kernel" "0"
SET_PROP "vendor" "persist.logd.radio" "0"
SET_PROP "vendor" "persist.logd.events" "0"
SET_PROP "vendor" "persist.logd.main" "0"

# --- I/O scheduler tuning for flash storage ---
SET_PROP "vendor" "ro.sys.fw.dex2oat_thread_count" "4"

# --- Process limits (RAM + battery) ---
SET_PROP "vendor" "ro.sys.fw.bg_apps_limit" "20"
SET_PROP "vendor" "ro.sys.fw.empty_app_percent" "50"
SET_PROP "vendor" "ro.sys.fw.trim_empty_percent" "100"
SET_PROP "vendor" "ro.sys.fw.trim_cache_percent" "100"

# --- Disable unnecessary debugging ---
SET_PROP "vendor" "persist.sys.assert" "0"
SET_PROP "vendor" "persist.sys.logd" "0"

LOG "[performance] Applied max performance & battery optimizations"

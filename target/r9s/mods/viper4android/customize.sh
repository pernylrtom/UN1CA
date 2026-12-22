#!/system/bin/sh
# ViPER4Android FX installer for UN1CA Apex
# Installs audio_effects.conf patch, init service, and config

echo "[ViPER4Android] Installing V4A audio processing..."

# Ensure directories exist
mkdir -p /system/etc
mkdir -p /system/etc/init
mkdir -p /system/lib
mkdir -p /system/lib/soundfx

# Copy audio_effects.conf patch (merges V4A into existing audio policy)
if [ -f system/etc/audio_effects.conf ]; then
    cp -a system/etc/audio_effects.conf /system/etc/audio_effects.conf
fi

# Copy init service
if [ -f system/etc/init/viper4android.rc ]; then
    cp -a system/etc/init/viper4android.rc /system/etc/init/viper4android.rc
    chmod 644 /system/etc/init/viper4android.rc
fi

# Copy config
if [ -f system/etc/viper4android.conf ]; then
    cp -a system/etc/viper4android.conf /system/etc/viper4android.conf
    chmod 644 /system/etc/viper4android.conf
fi

# Copy native library (placeholder - replace with real libv4a_fx_ics.so from ViPER4Android)
if [ -f system/lib/libv4a_fx_ics.so ]; then
    cp -a system/lib/libv4a_fx_ics.so /system/lib/libv4a_fx_ics.so
    chmod 644 /system/lib/libv4a_fx_ics.so
fi

# Copy soundfx library path (Android audio effect HAL)
if [ -f system/lib/soundfx/libv4a_fx_ics.so ]; then
    cp -a system/lib/soundfx/libv4a_fx_ics.so /system/lib/soundfx/libv4a_fx_ics.so
    chmod 644 /system/lib/soundfx/libv4a_fx_ics.so
fi

# Set SELinux context if available
restorecon -R /system/etc/audio_effects.conf 2>/dev/null || true
restorecon -R /system/etc/init/viper4android.rc 2>/dev/null || true

echo "[ViPER4Android] Installation complete. Reboot to activate V4A audio processing."

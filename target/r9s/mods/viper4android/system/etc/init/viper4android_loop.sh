#!/system/bin/sh
# ViPER4Android FX - initialization loop
# Ensures V4A library is loaded and audio effect is active

LOG=/data/local/tmp/viper4android.log
echo "[$(date)] ViPER4Android FX starting..." >> $LOG

# Wait for audioflinger and mediaserver
for i in $(seq 1 30); do
    if [ -d /system/lib/soundfx ]; then
        break
    fi
    sleep 1
done

# Set V4A enabled property
setprop sys.v4a.enabled 1

# Load V4A library if present
if [ -f /system/lib/soundfx/libv4a_fx_ics.so ]; then
    echo "[$(date)] V4A library found at /system/lib/soundfx/libv4a_fx_ics.so" >> $LOG
    chmod 644 /system/lib/soundfx/libv4a_fx_ics.so
else
    echo "[$(date)] WARNING: V4A library not found. Install ViPER4Android APK and extract libv4a_fx_ics.so to /system/lib/soundfx/" >> $LOG
fi

# Keep service alive (V4A is loaded by audioflinger via audio_effects.conf)
while true; do
    sleep 60
done

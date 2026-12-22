#!/system/bin/sh
# App Locker loop - monitor foreground app and lock if in blocklist
LOG=/data/local/tmp/applocker.log
DB=/data/misc/applocker/locked_apps.txt
mkdir -p /data/misc/applocker

echo "[$(date)] App Locker started" >> $LOG

setprop sys.applocker.enabled 1

# Default locked apps (empty - user configures via Settings)
echo "" > "$DB" 2>/dev/null || true

while true; do
    FG=$(dumpsys activity activities 2>/dev/null | grep -m1 "mResumedActivity" | awk '{print $NF}' | tr -d '{}')
    
    if [ -n "$FG" ] && grep -qx "$FG" "$DB" 2>/dev/null; then
        echo "[$(date)] Locked app in foreground: $FG" >> $LOG
        # In real implementation: show lock screen overlay via WindowManager
        input keyevent KEYCODE_LOCK_SCREEN 2>/dev/null || true
    fi
    
    sleep 2
done
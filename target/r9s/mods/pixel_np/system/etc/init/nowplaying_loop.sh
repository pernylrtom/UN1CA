#!/system/bin/sh
# Pixel Now Playing loop - listens for music and matches against local DB
LOG=/data/local/tmp/nowplaying.log
DB_DIR=/data/misc/nowplaying
mkdir -p "$DB_DIR"

echo "[$(date)] Pixel Now Playing started" >> $LOG

setprop sys.nowplaying.enabled 1

while true; do
    # Check if audio is playing (simplified detection via audioflinger state)
    if dumpsys audio 2>/dev/null | grep -q "music.*active"; then
        echo "[$(date)] Music detected, checking fingerprint..." >> $LOG
        # In real implementation: call nowplayingd binary with local DB match
        # /system/bin/nowplayingd --match --db $DB_DIR/fingerprints.db
    fi
    sleep 10
done

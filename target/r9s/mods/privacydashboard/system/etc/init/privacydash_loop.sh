#!/system/bin/sh
# Privacy Dashboard loop - log permission accesses
LOG=/data/local/tmp/privacydash.log
DB=/data/misc/privacydash/access_log.txt
mkdir -p /data/misc/privacydash

echo "[$(date)] Privacy Dashboard started" >> $LOG

setprop sys.privacydash.enabled 1

while true; do
    # Log recent permission accesses (simplified via appops)
    dumpsys appops 2>/dev/null | grep -E "RUN_ANY_IN_BACKGROUND|REQUEST_IGNORE_BATTERY_OPTIMIZATIONS|ACCESS_FINE_LOCATION|CAMERA|RECORD_AUDIO" >> "$DB" 2>/dev/null || true
    
    sleep 300
done
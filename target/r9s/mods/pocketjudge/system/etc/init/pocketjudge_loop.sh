#!/system/bin/sh
# Pocket Judge loop - intelligent pocket detection with heuristics
LOG=/data/local/tmp/pocketjudge.log
echo "[$(date)] Pocket Judge started" >> $LOG

setprop sys.pocketjudge.enabled 1

while true; do
    PROX=$(cat /sys/class/proximity/proximity0/value 2>/dev/null)
    LIGHT=$(cat /sys/class/iio-adc/iio:device0/in_illuminance_raw 2>/dev/null || echo 1000)
    ACCEL=$(cat /sys/class/iio-adc/iio:device0/in_accel_magnitude_raw 2>/dev/null || echo 0)
    
    # Pocket heuristic: covered + dark + stationary or moving with body
    if [ "$PROX" = "0" ] && [ "$LIGHT" -lt 20 ] 2>/dev/null; then
        echo "[$(date)] Pocket Judge: pocket detected" >> $LOG
        echo 0 > /sys/devices/virtual/input/input*/enabled 2>/dev/null || true
    else
        echo 1 > /sys/devices/virtual/input/input*/enabled 2>/dev/null || true
    fi
    
    sleep 3
done
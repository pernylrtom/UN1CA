#!/system/bin/sh
# Quick Tap loop - detect double-tap on back via accelerometer
LOG=/data/local/tmp/quick_tap.log
echo "[$(date)] Quick Tap started" >> $LOG

setprop sys.quick_tap.enabled 1

LAST_TAP=0
TAP_WINDOW=500 # ms

while true; do
    # Read accelerometer data from IIO subsystem
    ACCEL_X=$(cat /sys/class/iio-adc/iio:device0/in_accel_x_raw 2>/dev/null || cat /sys/bus/iio/devices/iio:device0/in_accel_x_raw 2>/dev/null || echo 0)
    
    if [ -n "$ACCEL_X" ] && [ "$ACCEL_X" -gt 15000 ] 2>/dev/null; then
        NOW=$(date +%s%N)
        DIFF=$(( (NOW - LAST_TAP) / 1000000 ))
        
        if [ "$DIFF" -lt "$TAP_WINDOW" ] && [ "$DIFF" -gt 50 ]; then
            echo "[$(date)] Quick Tap detected - triggering action" >> $LOG
            # Trigger action: screenshot (power + volume down simulation via keyevent)
            input keyevent KEYCODE_CAMERA 2>/dev/null || true
        fi
        LAST_TAP=$NOW
    fi
    
    # Busybox-compatible sleep (integer seconds only)
    sleep 1
done

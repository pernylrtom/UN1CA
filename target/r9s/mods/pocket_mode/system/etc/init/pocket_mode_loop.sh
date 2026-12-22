#!/system/bin/sh
# Pocket Mode loop - detect proximity + darkness = pocket
LOG=/data/local/tmp/pocket_mode.log
echo "[$(date)] Pocket Mode started" >> $LOG

setprop sys.pocket_mode.enabled 1

while true; do
    # Read proximity sensor (value 0 = covered)
    PROX_VAL=$(cat /sys/class/proximity/proximity0/value 2>/dev/null)
    
    # Read light sensor (lux)
    LIGHT=$(cat /sys/class/iio-adc/iio:device0/in_illuminance_raw 2>/dev/null || cat /sys/bus/iio/devices/iio:device0/in_illuminance_raw 2>/dev/null)
    
    # If covered and dark, device is likely in pocket
    if [ "$PROX_VAL" = "0" ] 2>/dev/null && [ -n "$LIGHT" ] && [ "$LIGHT" -lt 10 ] 2>/dev/null; then
        echo "[$(date)] Pocket detected - disabling touch" >> $LOG
        # Disable touch by setting sysfs node if available
        echo 0 > /sys/devices/virtual/input/input*/enabled 2>/dev/null || true
    else
        echo 1 > /sys/devices/virtual/input/input*/enabled 2>/dev/null || true
    fi
    
    sleep 2
done

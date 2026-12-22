#!/system/bin/sh
# Smart Charging loop - limits charge to 80% by default, learns schedule
LOG=/data/local/tmp/smart_charge.log
echo "[$(date)] Smart Charging started" >> $LOG

setprop sys.smart_charge.enabled 1

CHARGE_LIMIT=80

while true; do
    LEVEL=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
    STATUS=$(cat /sys/class/power_supply/battery/status 2>/dev/null)
    
    if [ "$STATUS" = "Charging" ] && [ "$LEVEL" -ge "$CHARGE_LIMIT" ]; then
        echo 0 > /sys/class/power_supply/battery/charging_enabled 2>/dev/null || true
        echo "[$(date)] Charge limit reached: ${LEVEL}%" >> $LOG
    elif [ "$STATUS" != "Charging" ] || [ "$LEVEL" -lt "$((CHARGE_LIMIT - 10))" ]; then
        echo 1 > /sys/class/power_supply/battery/charging_enabled 2>/dev/null || true
    fi
    
    sleep 30
done

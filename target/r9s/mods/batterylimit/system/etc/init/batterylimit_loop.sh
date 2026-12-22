#!/system/bin/sh
# Battery Limit Loop - stops charging at 80% by default
# Edit BATT_LIMIT to change threshold (80, 90, 100)
BATT_LIMIT=80
LOG=/data/local/tmp/batterylimit.log
echo "[$(date)] BatteryLimit started (limit: ${BATT_LIMIT}%)" >> $LOG

while true; do
    LEVEL=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
    LEVEL=${LEVEL:-100}
    STATUS=$(cat /sys/class/power_supply/battery/status 2>/dev/null)

    if [ "$STATUS" = "Charging" ] && [ "$LEVEL" -ge "$BATT_LIMIT" ]; then
        echo 0 > /sys/class/power_supply/battery/charging_enabled 2>/dev/null || true
        echo "[$(date)] Charge limit reached: ${LEVEL}%, stopping charge" >> $LOG
    elif [ "$STATUS" != "Charging" ] || [ "$LEVEL" -lt "$((BATT_LIMIT - 5))" ]; then
        echo 1 > /sys/class/power_supply/battery/charging_enabled 2>/dev/null || true
    fi

    sleep 30
done

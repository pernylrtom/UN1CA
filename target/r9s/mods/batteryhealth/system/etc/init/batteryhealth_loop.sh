#!/system/bin/sh
# Battery Health Monitor loop - track wear, cycles, temperature
LOG=/data/local/tmp/batteryhealth.log
DB=/data/misc/batteryhealth/health.log
mkdir -p /data/misc/batteryhealth

echo "[$(date)] Battery Health started" >> $LOG

setprop sys.batteryhealth.enabled 1

while true; do
    LEVEL=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
    TEMP=$(cat /sys/class/power_supply/battery/temp 2>/dev/null)
    STATUS=$(cat /sys/class/power_supply/battery/status 2>/dev/null)
    VOLTAGE=$(cat /sys/class/power_supply/battery/voltage_now 2>/dev/null)
    CURRENT=$(cat /sys/class/power_supply/battery/current_now 2>/dev/null)
    
    echo "[$(date)] Level: $LEVEL% Temp: ${TEMP}mC Status: $STATUS Voltage: ${VOLTAGE}uV Current: ${CURRENT}uA" >> "$DB"
    
    sleep 300
done
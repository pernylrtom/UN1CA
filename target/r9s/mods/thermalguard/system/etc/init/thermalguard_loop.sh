#!/system/bin/sh
# ThermalGuard loop - adaptive cooling with custom thresholds
# Exynos 2100: big cluster 2.9GHz, middle 2.8GHz, little 2.2GHz
LOG=/data/local/tmp/thermalguard.log
echo "[$(date)] ThermalGuard started" >> $LOG

while true; do
    # Read SoC temperature (mCelsius)
    TEMP=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1)
    TEMP=${TEMP:-50000}

    if [ "$TEMP" -gt 45000 ]; then
        # 45C+: soft throttle big cores
        echo 2400000 > /sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2400000 > /sys/devices/system/cpu/cpu5/cpufreq/scaling_max_freq 2>/dev/null || true
        echo "[$(date)] Soft throttle at ${TEMP}mC" >> $LOG
    elif [ "$TEMP" -gt 50000 ]; then
        # 50C+: harder throttle
        echo 2000000 > /sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2000000 > /sys/devices/system/cpu/cpu5/cpufreq/scaling_max_freq 2>/dev/null || true
        echo "[$(date)] Hard throttle at ${TEMP}mC" >> $LOG
    elif [ "$TEMP" -gt 55000 ]; then
        # 55C+: emergency
        echo 1600000 > /sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 1600000 > /sys/devices/system/cpu/cpu5/cpufreq/scaling_max_freq 2>/dev/null || true
        echo "[$(date)] Emergency throttle at ${TEMP}mC" >> $LOG
    else
        # Normal: restore full frequencies
        echo 2808000 > /sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2808000 > /sys/devices/system/cpu/cpu5/cpufreq/scaling_max_freq 2>/dev/null || true
    fi

    sleep 5
done

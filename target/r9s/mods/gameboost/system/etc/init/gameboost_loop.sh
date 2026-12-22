#!/system/bin/sh
# GameBoost loop - monitors foreground package and boosts Exynos 2100 clusters
LOG=/data/local/tmp/gameboost.log
echo "[$(date)] GameBoost started" >> $LOG

while true; do
    FG=$(dumpsys activity activities 2>/dev/null | grep -m1 "mResumedActivity" | awk '{print $NF}' | tr -d '{}')
    if echo "$FG" | grep -qiE "com.epicgames|com.tencent.ig|com.kakao|com.niantic|com.miHoYo|com.tencent.tmgp|com.google.android.apps.maps|com.facebook.katana|com.instagram.android|com.twitter.android|com.discord|com.spotify.music"; then
        echo "[$(date)] Game/app detected: $FG" >> $LOG
        echo 1 > /sys/devices/system/cpu/cpufreq/boost 2>/dev/null || true
        echo 2808000 > /sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2808000 > /sys/devices/system/cpu/cpu5/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2496000 > /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2496000 > /sys/devices/system/cpu/cpu1/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2496000 > /sys/devices/system/cpu/cpu2/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 2496000 > /sys/devices/system/cpu/cpu3/cpufreq/scaling_max_freq 2>/dev/null || true
        echo 0 > /sys/devices/system/cpu/cpu0/online 2>/dev/null || true
        echo 0 > /sys/devices/system/cpu/cpu1/online 2>/dev/null || true
        echo 0 > /sys/devices/system/cpu/cpu2/online 2>/dev/null || true
        echo 0 > /sys/devices/system/cpu/cpu3/online 2>/dev/null || true
        echo 1 > /sys/class/kgsl/kgsl-3d0/boost 2>/dev/null || true
        echo 949000000 > /sys/class/kgsl/kgsl-3d0/gpuclock 2>/dev/null || true
    else
        echo 0 > /sys/devices/system/cpu/cpufreq/boost 2>/dev/null || true
        echo 1 > /sys/devices/system/cpu/cpu0/online 2>/dev/null || true
        echo 1 > /sys/devices/system/cpu/cpu1/online 2>/dev/null || true
        echo 1 > /sys/devices/system/cpu/cpu2/online 2>/dev/null || true
        echo 1 > /sys/devices/system/cpu/cpu3/online 2>/dev/null || true
        echo 0 > /sys/class/kgsl/kgsl-3d0/boost 2>/dev/null || true
    fi
    sleep 2
done

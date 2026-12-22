#!/system/bin/sh
# Gaming Mode Pro loop - maintain gaming optimizations
LOG=/data/local/tmp/gamingmode.log
echo "[$(date)] Gaming Mode started" >> $LOG

setprop sys.gamingmode.enabled 1

# Block notifications
cmd notification policy set-priority 0 2>/dev/null || true

# Lock screen rotation
settings put system user_rotation 0 2>/dev/null || true
settings put system accelerometer_rotation 0 2>/dev/null || true

# Disable auto brightness
settings put system screen_brightness_mode 0 2>/dev/null || true

# Boost CPU/GPU
echo 1 > /sys/devices/system/cpu/cpufreq/boost 2>/dev/null || true
echo 1 > /sys/class/kgsl/kgsl-3d0/boost 2>/dev/null || true

# Keep optimizations active
while true; do
    sleep 10
done
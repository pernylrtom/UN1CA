#!/system/bin/sh
# Instant Wake - optimize wake sources and display latency
echo "Optimizing wake latency..."

# Double-tap to wake
echo 1 > /sys/devices/virtual/input/input*/wake_gesture 2>/dev/null || true

# Lift to wake
echo 1 > /sys/devices/virtual/input/input*/lift_wake 2>/dev/null || true

# Reduce display wake latency
echo 0 > /sys/class/graphics/fb0/blank 2>/dev/null || true

echo "[InstantWake] Applied"

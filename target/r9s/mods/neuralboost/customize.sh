#!/system/bin/sh
# NeuralBoost NPU Engine installer
echo "[NeuralBoost] Enabling NPU acceleration..."

# NPU sysfs permissions and governor
chmod 666 /dev/npu0 2>/dev/null || true
chmod 666 /dev/s2nnr 2>/dev/null || true
chmod 666 /dev/samsung_npu 2>/dev/null || true

# Enable NPU boost mode if supported
echo 1 > /sys/class/sec/npu/boost 2>/dev/null || true
echo performance > /sys/class/sec/npu/governor 2>/dev/null || true

echo "[NeuralBoost] NPU acceleration enabled"

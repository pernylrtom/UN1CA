#!/system/bin/sh
# NeuralBoost loop - keeps NPU governor in performance mode
while true; do
    echo performance > /sys/class/sec/npu/governor 2>/dev/null || true
    echo 1 > /sys/class/sec/npu/boost 2>/dev/null || true
    sleep 30
done

#!/system/bin/sh
# Privacy Shield - permissions and property overrides
echo "[Privacy Shield] Installing..."

# Set system properties for model spoofing
setprop ro.product.model SM-S918B 2>/dev/null || true
setprop ro.product.name crane5g 2>/dev/null || true
setprop ro.product.device crane5g 2>/dev/null || true

echo "[Privacy Shield] Done"

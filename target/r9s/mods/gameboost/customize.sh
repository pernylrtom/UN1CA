#!/system/bin/sh
# GameBoost Engine installer
mkdir -p /system/etc/init
cp -a system/etc/init/gameboost.rc /system/etc/init/gameboost.rc 2>/dev/null || true
cp -a system/etc/init/gameboost_loop.sh /system/etc/init/gameboost_loop.sh 2>/dev/null || true
chmod 755 /system/etc/init/gameboost_loop.sh 2>/dev/null || true
echo "[GameBoost] Installed"

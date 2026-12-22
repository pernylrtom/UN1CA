#!/system/bin/sh
# Pixel Now Playing installer
echo "[Pixel Now Playing] Installing on-device music recognition..."

mkdir -p /system/etc/init
mkdir -p /system/app/NowPlaying

cp -a system/etc/init/nowplaying.rc /system/etc/init/nowplaying.rc 2>/dev/null || true
cp -a system/etc/nowplaying.conf /system/etc/nowplaying.conf 2>/dev/null || true

echo "[Pixel Now Playing] Installed. Requires NowPlaying APK with local fingerprint database."

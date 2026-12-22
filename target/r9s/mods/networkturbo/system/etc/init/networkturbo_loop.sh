#!/system/bin/sh
# Network Turbo - TCP BBR and socket buffer tuning
echo "Applying Network Turbo..."

# TCP BBR congestion control
echo bbr > /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null || true
echo 1 > /proc/sys/net/ipv4/tcp_window_scaling 2>/dev/null || true
echo 1 > /proc/sys/net/ipv4/tcp_timestamps 2>/dev/null || true
echo 1 > /proc/sys/net/ipv4/tcp_sack 2>/dev/null || true

# Socket buffer tuning
echo 1048576 > /proc/sys/net/core/rmem_max 2>/dev/null || true
echo 1048576 > /proc/sys/net/core/wmem_max 2>/dev/null || true
echo 4096 87380 1048576 > /proc/sys/net/ipv4/tcp_rmem 2>/dev/null || true
echo 4096 65536 1048576 > /proc/sys/net/ipv4/tcp_wmem 2>/dev/null || true

# Wi-Fi aggressive roaming
echo 1 > /proc/net/wlan/aggressive_roaming 2>/dev/null || true

echo "[NetworkTurbo] Applied"

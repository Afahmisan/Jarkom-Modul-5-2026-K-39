#!/bin/bash
# Konfigurasi Router Fuyutsuki (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.134/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.4.57/29 dev eth1  # Gateway Switch-Terminal
ip link set eth1 up
ip addr replace 10.83.4.161/30 dev eth2  # Link ke Maya
ip link set eth2 up
ip addr replace 10.83.4.165/30 dev eth3  # Link ke Toji
ip link set eth3 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.133  # Default ke Gendou
ip route replace 10.83.3.192/27 via 10.83.4.162  # Cabang Maya
ip route replace 10.83.4.72/29 via 10.83.4.166  # Cabang Toji

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Fuyutsuki

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.134
	netmask 255.255.255.252
	gateway 10.83.4.133
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Terminal (10.83.4.56/29)
auto eth1
iface eth1 inet static
	address 10.83.4.57
	netmask 255.255.255.248

# Downstream ke Maya (10.83.4.160/30)
auto eth2
iface eth2 inet static
	address 10.83.4.161
	netmask 255.255.255.252
	up ip route replace 10.83.3.192/27 via 10.83.4.162

# Downstream ke Toji (10.83.4.164/30)
auto eth3
iface eth3 inet static
	address 10.83.4.165
	netmask 255.255.255.252
	up ip route replace 10.83.4.72/29 via 10.83.4.166
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/fuyutsuki.sh ] && bash /root/fuyutsuki.sh || true
IFEOF

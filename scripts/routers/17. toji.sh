#!/bin/bash
# Konfigurasi Router Toji (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.166/30 dev eth0  # Link ke Fuyutsuki
ip link set eth0 up
ip addr replace 10.83.4.73/29 dev eth1  # Gateway Switch-Dogma
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.165  # Default ke Fuyutsuki

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Toji

# Upstream ke Fuyutsuki
auto eth0
iface eth0 inet static
	address 10.83.4.166
	netmask 255.255.255.252
	gateway 10.83.4.165
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Dogma (10.83.4.72/29)
auto eth1
iface eth1 inet static
	address 10.83.4.73
	netmask 255.255.255.248
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/toji.sh ] && bash /root/toji.sh || true
IFEOF

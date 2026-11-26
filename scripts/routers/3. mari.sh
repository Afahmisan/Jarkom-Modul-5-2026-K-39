#!/bin/bash
# Konfigurasi Router Mari (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.138/30 dev eth0  # Link ke Yui
ip link set eth0 up
ip addr replace 10.83.4.33/28 dev eth1  # Gateway Switch-Dock
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.137  # Default ke Yui

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Mari

# Upstream ke Yui
auto eth0
iface eth0 inet static
	address 10.83.4.138
	netmask 255.255.255.252
	gateway 10.83.4.137
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Dock (10.83.4.32/28)
auto eth1
iface eth1 inet static
	address 10.83.4.33
	netmask 255.255.255.240
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/mari.sh ] && bash /root/mari.sh || true
IFEOF

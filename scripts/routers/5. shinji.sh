#!/bin/bash
# Konfigurasi Router Shinji (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.146/30 dev eth0  # Link ke Yui
ip link set eth0 up
ip addr replace 10.83.4.1/27 dev eth1  # Gateway Switch-Garden
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.145  # Default ke Yui

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Shinji

# Upstream ke Yui
auto eth0
iface eth0 inet static
	address 10.83.4.146
	netmask 255.255.255.252
	gateway 10.83.4.145
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Garden (10.83.4.0/27)
auto eth1
iface eth1 inet static
	address 10.83.4.1
	netmask 255.255.255.224
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/shinji.sh ] && bash /root/shinji.sh || true
IFEOF

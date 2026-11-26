#!/bin/bash
# Konfigurasi Router Rei (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.142/30 dev eth0  # Link ke Yui
ip link set eth0 up
ip addr replace 10.83.0.1/23 dev eth1  # Gateway Switch-Quarters
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.141  # Default ke Yui

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Rei

# Upstream ke Yui
auto eth0
iface eth0 inet static
	address 10.83.4.142
	netmask 255.255.255.252
	gateway 10.83.4.141
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Quarters (10.83.0.0/23)
auto eth1
iface eth1 inet static
	address 10.83.0.1
	netmask 255.255.254.0
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/rei.sh ] && bash /root/rei.sh || true
IFEOF

#!/bin/bash
# Konfigurasi Router Misato (Fase 2: Soal 2 & 3 — Idempotent)

sysctl -w net.ipv4.ip_forward=1

ip addr replace 10.83.4.126/30 dev eth0  # Link ke Gendou
ip link set eth0 up
ip addr replace 10.83.4.65/29 dev eth1  # Gateway Switch-Cage
ip link set eth1 up

# Static Routing (minimal & CIDR summarized)
ip route replace default via 10.83.4.125  # Default ke Gendou

echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Simpan permanen ke /etc/network/interfaces
cat << 'IFEOF' > /etc/network/interfaces
# /etc/network/interfaces - Router Misato

# Upstream ke Gendou
auto eth0
iface eth0 inet static
	address 10.83.4.126
	netmask 255.255.255.252
	gateway 10.83.4.125
	up echo "nameserver 8.8.8.8" > /etc/resolv.conf

# LAN lokal Switch-Cage (10.83.4.64/29)
auto eth1
iface eth1 inet static
	address 10.83.4.65
	netmask 255.255.255.248
	up sysctl -w net.ipv4.ip_forward=1
	post-up [ -f /root/misato.sh ] && bash /root/misato.sh || true
IFEOF
